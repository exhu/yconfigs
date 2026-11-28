# C Coding Style Rules

## 1. Formatting, Files & Documentation

* Use 2-space indentation, LF line endings, and a maximum line length of 80
  characters.

* Place opening `{` on the same line as declarations and control statements.

* Use lowercase-only file names.

* Use `/// Comment.` for single-line doc comments and `/** Comment. */` for
  multiline doc comments.

* Preserve existing comments and docstrings when modifying code.

## 2. Naming Conventions

* **Library prefix:** Prefix all public symbols with the library name
  (`<lib>_`, or `<proj>_<libname>_` for project wrappers such as
  `yvidtrim_sdl3_` or `yguilib_sdl3_`).

* **Types and enums:** `PascalCase` prefixed with `<lib>_` (e.g.,
  `my_lib_UserProfile`, `yguilib_sdl3_EventType`).

* **Defines, enum values, and public constants:** `UPPER_SNAKE_CASE` prefixed
  with `<LIB>_` (e.g., `MY_LIB_WINDOW_STYLE_NONE`).

* **Functions and variables:** `snake_case`; prefix public functions with
  `<lib>_` (e.g., `yvidtrim_sdl3_hello()`).

```
typedef struct my_lib_UserProfile {
  const char* user_name;
  const char* address_line;
} my_lib_UserProfile;

typedef enum my_lib_WindowStyle {
  MY_LIB_WINDOW_STYLE_NONE,
  MY_LIB_WINDOW_STYLE_RESIZEABLE,
} my_lib_WindowStyle;

```

## 3. Constness & Nullability Documentation

* **Const by default:** Prefer `const` for local variables that do not change.

* **Parameter & return docs:** Document parameters and return values,
  especially for plain types such as `int`.

* **Explicit `NULL` rules:** Always document whether `NULL` is valid for every
  accepted or returned pointer (or explicitly state `undefined` when wrapping
  third-party library behavior).

## 4. Wrapper Library Structure & API Design

* **File layout:** Place each private C wrapper library in
  `<proj>-clibs/<proj>_<libname>.[h|c]`, paired with a C test file
  `<proj>_<libname>_test.c`.

* **Single dependency per wrapper:** Wrap only one third-party C/C++ library
  per wrapper library.

* **Opaque handles & minimal API:** Expose minimal, purposeful functions and
  define wrapped third-party types and constants as opaque handles so external
  API details remain hidden behind the wrapper boundary.