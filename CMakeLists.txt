# CMake build, mainly for Visual Studio:
#   cmake -S . -B build-vs -G "Visual Studio 17 2022" -A x64
#   cmake --build build-vs --config Release
# (or open this folder directly in Visual Studio: File > Open > Folder)
cmake_minimum_required(VERSION 3.13)
project(MarbleTemple CXX)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(marble_temple
    src/main.cpp src/game.cpp src/track.cpp src/raster.cpp
    src/render.cpp src/ui.cpp src/input.cpp)

set(FREEGLUT_DIR ${CMAKE_SOURCE_DIR}/deps/freeglut CACHE PATH "FreeGLUT folder with include/ and lib/")

if(MSVC)
    # Bundled x64 freeglut.lib/.dll; the DLL is copied next to the exe after each build.
    target_include_directories(marble_temple PRIVATE ${FREEGLUT_DIR}/include)
    target_link_directories(marble_temple PRIVATE ${FREEGLUT_DIR}/lib/msvc-x64)
    target_link_libraries(marble_temple PRIVATE freeglut opengl32 glu32)
    target_compile_definitions(marble_temple PRIVATE _CRT_SECURE_NO_WARNINGS)
    target_compile_options(marble_temple PRIVATE /W4)
    set_target_properties(marble_temple PROPERTIES
        VS_DEBUGGER_WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
        LINK_FLAGS "/SUBSYSTEM:WINDOWS /ENTRY:mainCRTStartup")
    add_custom_command(TARGET marble_temple POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
                ${FREEGLUT_DIR}/bin/msvc-x64/freeglut.dll $<TARGET_FILE_DIR:marble_temple>)
elseif(WIN32)
    # MinGW: static freeglut, no DLL needed.
    target_include_directories(marble_temple PRIVATE ${FREEGLUT_DIR}/include)
    target_compile_definitions(marble_temple PRIVATE FREEGLUT_STATIC)
    target_compile_options(marble_temple PRIVATE -Wall -Wextra)
    target_link_libraries(marble_temple PRIVATE ${FREEGLUT_DIR}/lib/mingw/libfreeglut_static.a
                          opengl32 glu32 winmm gdi32 -static -mwindows)
else()
    find_package(OpenGL REQUIRED)
    find_package(GLUT REQUIRED)
    target_compile_options(marble_temple PRIVATE -Wall -Wextra)
    target_link_libraries(marble_temple PRIVATE GLUT::GLUT OpenGL::GL OpenGL::GLU)
endif()
