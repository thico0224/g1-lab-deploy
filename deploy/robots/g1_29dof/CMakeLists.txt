cmake_minimum_required(VERSION 3.12)
project(g1_29dof_controller)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(DEFINED ENV{CONDA_PREFIX})
  list(APPEND CMAKE_PREFIX_PATH "$ENV{CONDA_PREFIX}")
  link_directories("$ENV{CONDA_PREFIX}/lib")
endif()

set(UNITREE_SDK2_ROOT "$ENV{UNITREE_SDK2_ROOT}" CACHE PATH "Unitree SDK2 install prefix")
if(NOT UNITREE_SDK2_ROOT)
  set(UNITREE_SDK2_ROOT "/usr/local")
endif()

find_package(Boost REQUIRED COMPONENTS program_options)
find_package(yaml-cpp REQUIRED)
find_package(fmt REQUIRED)
find_package(spdlog REQUIRED)
find_package(Eigen3 REQUIRED)

find_library(UNITREE_SDK2_LIB unitree_sdk2 PATHS "${UNITREE_SDK2_ROOT}/lib" NO_DEFAULT_PATH)
find_library(DDSC_LIB ddsc PATHS "${UNITREE_SDK2_ROOT}/lib" NO_DEFAULT_PATH)
find_library(DDSCXX_LIB ddscxx PATHS "${UNITREE_SDK2_ROOT}/lib" NO_DEFAULT_PATH)

if(NOT UNITREE_SDK2_LIB OR NOT DDSC_LIB OR NOT DDSCXX_LIB)
  message(FATAL_ERROR "Could not find Unitree SDK2 libraries under ${UNITREE_SDK2_ROOT}/lib. Set UNITREE_SDK2_ROOT to the SDK2 install prefix.")
endif()

set(ONNXRUNTIME_ROOT "${PROJECT_SOURCE_DIR}/../../thirdparty/onnxruntime-linux-x64-1.22.0")
set(ONNXRUNTIME_LIB "${ONNXRUNTIME_ROOT}/lib/libonnxruntime.so.1.22.0")
if(NOT EXISTS "${ONNXRUNTIME_LIB}")
  message(FATAL_ERROR "Missing ONNX Runtime library: ${ONNXRUNTIME_LIB}")
endif()

include_directories(
  ${EIGEN3_INCLUDE_DIRS}
  ${UNITREE_SDK2_ROOT}/include
  ${UNITREE_SDK2_ROOT}/include/ddscxx
  ${UNITREE_SDK2_ROOT}/include/iceoryx/v2.0.2
  include
  ${ONNXRUNTIME_ROOT}/include
  ${PROJECT_SOURCE_DIR}/../../include/
)

file(GLOB_RECURSE ADD_SRC_LIST
  ${PROJECT_SOURCE_DIR}/src/*.cpp
)

add_library(${PROJECT_NAME}_lib ${ADD_SRC_LIST})
target_link_libraries(${PROJECT_NAME}_lib
  ${UNITREE_SDK2_LIB}
  ${DDSC_LIB}
  ${DDSCXX_LIB}
  rt
  pthread
  Boost::program_options
  yaml-cpp
  fmt::fmt
  spdlog::spdlog
  ${ONNXRUNTIME_LIB}
)

add_executable(g1_ctrl main.cpp)
target_link_libraries(g1_ctrl ${PROJECT_NAME}_lib)
set_target_properties(g1_ctrl PROPERTIES
  BUILD_RPATH "$ORIGIN/../../../thirdparty/onnxruntime-linux-x64-1.22.0/lib;${UNITREE_SDK2_ROOT}/lib"
)
