#include "unity.h"

#include "page_guard.h"

void setUp(void) {}
void tearDown(void) {}

static void test_blocks_wikihome_edit_and_delete(void) {
  TEST_ASSERT_TRUE(protected_page_action_blocked("WikiHome", "edit"));
  TEST_ASSERT_TRUE(protected_page_action_blocked("WikiHome", "delete"));
}

static void test_blocks_wikifiles_edit_and_delete(void) {
  TEST_ASSERT_TRUE(protected_page_action_blocked("WikiFiles", "edit"));
  TEST_ASSERT_TRUE(protected_page_action_blocked("WikiFiles", "delete"));
}

static void test_blocks_wikihelp_edit_and_delete(void) {
  TEST_ASSERT_TRUE(protected_page_action_blocked("WikiHelp", "edit"));
  TEST_ASSERT_TRUE(protected_page_action_blocked("WikiHelp", "delete"));
}

static void test_allows_plain_get_on_protected_pages(void) {
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHome", NULL));
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiFiles", NULL));
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHelp", NULL));
}

static void test_allows_protected_pages_with_unrelated_args(void) {
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHome", "expr=foo"));
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHome", ""));
}

static void test_allows_other_pages_edit_or_delete(void) {
  TEST_ASSERT_FALSE(protected_page_action_blocked("SomeNote", "edit"));
  TEST_ASSERT_FALSE(protected_page_action_blocked("SomeNote", "delete"));
}

static void test_is_exact_match_not_prefix(void) {
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHomeExtra", "edit"));
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHelpExtra", "edit"));
}

static void test_is_exact_arg_match_not_case_insensitive(void) {
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHome", "EDIT"));
  TEST_ASSERT_FALSE(protected_page_action_blocked("WikiHome", "editme"));
}

static void test_handles_null_page(void) {
  TEST_ASSERT_FALSE(protected_page_action_blocked(NULL, "edit"));
}

int main(void) {
  UNITY_BEGIN();
  RUN_TEST(test_blocks_wikihome_edit_and_delete);
  RUN_TEST(test_blocks_wikifiles_edit_and_delete);
  RUN_TEST(test_blocks_wikihelp_edit_and_delete);
  RUN_TEST(test_allows_plain_get_on_protected_pages);
  RUN_TEST(test_allows_protected_pages_with_unrelated_args);
  RUN_TEST(test_allows_other_pages_edit_or_delete);
  RUN_TEST(test_is_exact_match_not_prefix);
  RUN_TEST(test_is_exact_arg_match_not_case_insensitive);
  RUN_TEST(test_handles_null_page);
  return UNITY_END();
}
