#include "hello/hello.hpp"

#include <iostream>

namespace hello {
int print_hello() {
  std::cout << "Hello from hello_shared" << '\n';
  return 42;
}
}  // namespace hello

extern "C" {
int hello_print_hello(void) {
  return hello::print_hello();
}
}
