#pragma once

namespace hello {
int print_hello();
}

#ifdef __cplusplus
extern "C" {
#endif

int hello_print_hello(void);

#ifdef __cplusplus
}
#endif
