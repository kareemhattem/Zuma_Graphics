# Marble Temple (Zuma-style marble shooter) - Makefile for MinGW (w64devkit / MSYS2) and Linux / macOS.
#   make          build the game
#   make run      build and start it
#   make test     build and run the headless logic tests
#   make clean    remove build output

CXX      ?= g++
CXXFLAGS := -std=c++11 -O2 -Wall -Wextra -Isrc
SOURCES  := src/main.cpp src/game.cpp src/track.cpp src/raster.cpp src/render.cpp src/ui.cpp src/input.cpp
HEADERS  := $(wildcard src/*.h)
TEST_SOURCES := tests/sanity_test.cpp src/game.cpp src/track.cpp

ifeq ($(OS),Windows_NT)
    # Uses the FreeGLUT bundled in deps/ (static library, so no DLL is needed next to the exe).
    FREEGLUT_DIR ?= deps/freeglut
    CXXFLAGS += -I$(FREEGLUT_DIR)/include -DFREEGLUT_STATIC
    LDLIBS   := -L$(FREEGLUT_DIR)/lib/mingw -lfreeglut_static -lopengl32 -lglu32 -lwinmm -lgdi32 \
                -static -mwindows
    TARGET   := marble_temple.exe
    TEST_BIN := build/sanity_test.exe
else
    UNAME := $(shell uname -s)
    ifeq ($(UNAME),Darwin)
        LDLIBS := -framework OpenGL -framework GLUT
        CXXFLAGS += -Wno-deprecated-declarations
    else
        LDLIBS := -lglut -lGLU -lGL -lm
    endif
    TARGET   := marble_temple
    TEST_BIN := build/sanity_test
endif

all: $(TARGET)

$(TARGET): $(SOURCES) $(HEADERS)
	$(CXX) $(CXXFLAGS) $(SOURCES) -o $@ $(LDLIBS)

run: $(TARGET)
	./$(TARGET)

# Debug build with standard-library bounds checks; runs from build/ so the
# tests do not overwrite the real high-score file.
test: $(TEST_SOURCES) $(HEADERS)
	mkdir -p build
	$(CXX) -std=c++11 -g -O1 -Wall -Wextra -D_GLIBCXX_ASSERTIONS -Isrc $(TEST_SOURCES) -o $(TEST_BIN)
	cd build && ./$(notdir $(TEST_BIN))

clean:
	rm -f $(TARGET) $(TEST_BIN) build/best_score.txt

.PHONY: all run test clean
