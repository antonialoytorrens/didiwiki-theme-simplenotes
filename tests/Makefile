CC      ?= cc
CFLAGS  ?= -std=gnu89 -Wall -Wextra -g
VENDOR  := ../vendor

UNITY_SRC  := $(VENDOR)/unity/src/unity.c
CMOCKA_SRC := $(VENDOR)/cmocka/src/cmocka.c

CMOCKA_DEFS := -DHAVE_MALLOC_H -DHAVE_INTTYPES_H -DHAVE_SIGNAL_H -DHAVE_STRINGS_H -D_DEFAULT_SOURCE

.PHONY: test clean

test: unity_tests cmocka_tests
	./unity_tests
	./cmocka_tests

unity_tests: test_page_guard.c page_guard.c $(UNITY_SRC)
	$(CC) $(CFLAGS) -I$(VENDOR)/unity/src -o $@ $^

cmocka_tests: test_request_guard.c request_guard.c page_guard.c $(CMOCKA_SRC)
	$(CC) $(CFLAGS) $(CMOCKA_DEFS) -I$(VENDOR)/cmocka/include -o $@ $^

clean:
	rm -f unity_tests cmocka_tests
