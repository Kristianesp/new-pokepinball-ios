/* OpenGL entry points (nx_gl.h), loaded through SDL. */
#define NX_GL_NO_ALIASES
#include "nx_gl.h"

#include <SDL.h>
#include <stdio.h>

#include "nx_platform.h"

#define NX_GL_DEFINE(type, name) type nx_##name;
NX_GL_FUNCTIONS(NX_GL_DEFINE)
NX_GL_LATER_FUNCTIONS(NX_GL_DEFINE)
NX_GL_VERTEX_BINDING_FUNCTIONS(NX_GL_DEFINE)
NX_GL_BLOCK_BINDING_FUNCTIONS(NX_GL_DEFINE)
NX_GL_DESKTOP_FUNCTIONS(NX_GL_DEFINE)
NX_GL_ES_FUNCTIONS(NX_GL_DEFINE)
NX_GL_OPTIONAL_FUNCTIONS(NX_GL_DEFINE)
#undef NX_GL_DEFINE

bool NxGl_Load(void)
{
#define NX_GL_LOAD(type, name)                                    \
    nx_##name = (type)SDL_GL_GetProcAddress(#name);               \
    if (nx_##name == NULL)                                        \
    {                                                             \
        NxLog_Write(NX_LOG_ERROR, "GL: no %s", #name);            \
        return false;                                             \
    }
    NX_GL_FUNCTIONS(NX_GL_LOAD)
    NX_GL_LATER_FUNCTIONS(NX_GL_LOAD)
    NX_GL_VERTEX_BINDING_FUNCTIONS(NX_GL_LOAD)
    NX_GL_BLOCK_BINDING_FUNCTIONS(NX_GL_LOAD)
    NX_GL_DESKTOP_FUNCTIONS(NX_GL_LOAD)
    NX_GL_ES_FUNCTIONS(NX_GL_LOAD)
#undef NX_GL_LOAD
#define NX_GL_LOAD_OPTIONAL(type, name) nx_##name = (type)SDL_GL_GetProcAddress(#name);
    NX_GL_OPTIONAL_FUNCTIONS(NX_GL_LOAD_OPTIONAL)
#undef NX_GL_LOAD_OPTIONAL
    return true;
}

static GLuint Shader(GLenum type, const char *source)
{
    GLuint shader = nx_glCreateShader(type);
    GLint ok = 0;
    char log[1024];

    nx_glShaderSource(shader, 1, &source, NULL);
    nx_glCompileShader(shader);
    nx_glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
    if (!ok)
    {
        nx_glGetShaderInfoLog(shader, sizeof(log), NULL, log);
        NxLog_Write(NX_LOG_ERROR, "GL shader: %s", log);
        nx_glDeleteShader(shader);
        return 0;
    }
    return shader;
}

#ifdef NX_GL_BY_NAME
/* ES 3.0 and GL 4.1 shaders have no layout(binding): shaders.py names each
 * sampler after its unit, and the one uniform block goes to binding 0 here. */
static void BindByName(GLuint program)
{
    GLuint block = nx_glGetUniformBlockIndex(program, "Block");
    GLint previous = 0;

    if (block != GL_INVALID_INDEX)
        nx_glUniformBlockBinding(program, block, 0);
    nx_glGetIntegerv(GL_CURRENT_PROGRAM, &previous);
    nx_glUseProgram(program);
    for (int unit = 0; unit < 16; unit++)
    {
        char name[16];
        GLint location;

        snprintf(name, sizeof(name), "nxs_%d", unit);
        location = nx_glGetUniformLocation(program, name);
        if (location >= 0)
            nx_glUniform1i(location, unit);
    }
    nx_glUseProgram((GLuint)previous);
}
#endif

GLuint NxGl_Program(const char *vertex, const char *fragment, const char *const *attributes)
{
    GLuint vs = Shader(GL_VERTEX_SHADER, vertex), fs = Shader(GL_FRAGMENT_SHADER, fragment), program;
    GLint ok = 0;
    char log[1024];

    if (vs == 0 || fs == 0)
        return 0;
    program = nx_glCreateProgram();
    nx_glAttachShader(program, vs);
    nx_glAttachShader(program, fs);
    for (GLuint i = 0; attributes != NULL && attributes[i] != NULL; i++)
        nx_glBindAttribLocation(program, i, attributes[i]);
    nx_glLinkProgram(program);
    nx_glDeleteShader(vs);
    nx_glDeleteShader(fs);
    nx_glGetProgramiv(program, GL_LINK_STATUS, &ok);
    if (!ok)
    {
        nx_glGetProgramInfoLog(program, sizeof(log), NULL, log);
        NxLog_Write(NX_LOG_ERROR, "GL program: %s", log);
        nx_glDeleteProgram(program);
        return 0;
    }
#ifdef NX_GL_BY_NAME
    BindByName(program);
#endif
    return program;
}
