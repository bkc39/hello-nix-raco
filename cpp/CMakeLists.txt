cmake_minimum_required(VERSION 3.20)
project(hello-nix-raco-native VERSION 0.1.0 LANGUAGES CXX)

include(CTest)
include(GNUInstallDirs)

set(CMAKE_CXX_STANDARD 26)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(hello_shared SHARED
  src/hello.cpp
)
add_library(hello::shared ALIAS hello_shared)

target_include_directories(hello_shared
  PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
)

if(BUILD_TESTING)
  find_package(GTest REQUIRED)
  include(GoogleTest)

  add_executable(hello_shared_test
    tests/hello_test.cpp
  )

  target_link_libraries(hello_shared_test
    PRIVATE
      hello_shared
      GTest::gtest_main
  )

  gtest_discover_tests(hello_shared_test)
endif()

install(TARGETS hello_shared
  EXPORT helloSharedTargets
  LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
  ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
  RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})

install(EXPORT helloSharedTargets
  FILE helloSharedTargets.cmake
  NAMESPACE hello::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/hello_shared
)
