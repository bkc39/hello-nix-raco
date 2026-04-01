#include "hello/hello.hpp"

#include <gtest/gtest.h>

#include <string>

namespace {

TEST(HelloSharedTest, PrintsGreetingAndReturns42) {
  testing::internal::CaptureStdout();
  const int result = hello::print_hello();
  const std::string output = testing::internal::GetCapturedStdout();

  EXPECT_EQ(result, 42);
  EXPECT_EQ(output, "Hello from hello_shared\n");
}

TEST(HelloSharedTest, ExternCWrapperReturns42) {
  testing::internal::CaptureStdout();
  const int result = hello_print_hello();
  const std::string output = testing::internal::GetCapturedStdout();

  EXPECT_EQ(result, 42);
  EXPECT_EQ(output, "Hello from hello_shared\n");
}

}  // namespace
