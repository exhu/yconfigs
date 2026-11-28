# D Coding Style Rules

## 1. Formatting, Files & Documentation
- Use 2-space indentation, LF line endings, and a maximum line length of 80
  characters.
- Place opening `{` on the same line as declarations and control statements.
- Use lowercase-only file names.
- Use `/// Comment.` for single-line doc comments and `/** Comment. */` for
  multiline doc comments.
- Preserve existing comments and docstrings when modifying code.

## 2. Naming Conventions
- **Modules:** `lowercase`.
- **Types** (classes, structs, interfaces, enums): `PascalCase`.
- **Functions, methods, variables, fields, enum values:** `camelCase`.
- **Digits in names:** Treat digits as capital letters, so a lowercase letter
  follows a digit (e.g., `Path2d`).
- **Acronyms:** Do not use consecutive capital letters; use `Id`, `makeGuid`,
  `colorRgb` (not `ID`, `makeGUID`, `colorRGB`).
- **Underscores:** Do not use leading or trailing underscores in symbol names.
- **Backing fields:** When a private field clashes with an accessor name,
  prepend an `f` prefix (e.g., `fUnitsScaling`, not `unitsScaling_`).
- **Getters & setters** (applies with or without `@property`):
  - Never use `get...` or `set...` prefixes.
  - Getters: `Type propertyName()`; if not marked `@property`, call explicitly
    with parentheses `()`.
  - Setters: `void propertyName(Type newValue)`.

## 3. Function Signatures & Size
- **No function/method overloading** (except for visitor patterns or
  serialization/conversion). Name each function to reflect its return value and
  arguments using `<returnMeaning>From<ArgMeaning>` or
  `<action>With<ArgMeaning>`:
  ```d
  // GOOD
  TimerId startCallbackTimer(
    uint intervalMs, TimerMode mode, TimerCallback cb
  );
  TimerId startControllerTimer(
    Controller target, uint intervalMs, TimerMode mode
  );
  void drawText(TextParameters text);
  void drawString(string text);
  void drawTextAt(string text, PointF pos);

  // BAD
  TimerId startTimer(uint intervalMs, TimerMode mode, TimerCallback cb);
  TimerId startTimer(Controller target, uint intervalMs = 16);
  void draw(TextParameters text);
  void draw(string text);
  ```
- **No default parameter values:** All parameters must be passed explicitly.
- **Parameter order:** Place the primary semantic parameter first (e.g., `text`
  in `drawTextAt`).
- **Many parameters (> 5):** Group them into a parameter `struct` passed as
  `in` or `ref`, using fluent `with...` builder methods:
  ```d
  struct TextParameters {
    string text;
    ColorF color;

    TextParameters* withText(string text) {
      this.text = text;
      return this;
    }

    TextParameters* withColor(ColorF color) {
      this.color = color;
      return this;
    }
  }
  ```
- **Return values vs `out`/`ref`:**
  - Never use `out` parameters in functions, methods, or constructors.
  - Never use `ref` parameters to return results or output flags.
  - Return `std.typecons.Nullable!T` for optional single-value results.
  - Return a named `struct` (or `class` if reference semantics are required)
    for multiple results.
  - Permitted `ref` uses:
    - In-place mutation of an existing state, context, cache, or handle.
    - Hot-path reusable buffers (e.g., `ref Appender`, fixed-capacity buffers).
    - Fluent struct builders and large input parameter structs (`in`,
      `const ref`, or `ref`).
- **Function size:** Split functions longer than ~50 lines or containing
  distinct semantic blocks into smaller helper functions.

## 4. Null Safety, Invariants & Error Handling
- Reference types and pointers in parameters and return values are non-null by
  default. Explicitly document in the doc comment whenever `null` is permitted.
- Assert non-null arguments in constructors (`assert(arg !is null);`).
- For fields that must never be `null`, enforce them in a struct/class
  `invariant` block (`invariant { assert(field !is null); }`) rather than
  scattering null checks or constructing silent empty objects.
- Disable default construction (`@disable this();`) when a non-null field
  requires a constructor argument.
- Avoid placing `assert` inside `scope(exit)` blocks, as assertions triggered
  during stack unwinding can cause infinite loops.

## 5. Types, Constructors, Const & Visibility
- **Const by default:** Prefer `const` for local variables and fields that do
  not change.
- **Visibility section order:** Declare `public` members first, then
  `protected`, then `private`.
- **Visibility labels:** Use section labels rather than per-declaration
  visibility attributes:
  ```d
  // GOOD
  void myPublicFunction() {}

  private:
  void myPrivateFunction() {}

  // BAD
  public void myPublicFunction() {}
  private void myPrivateFunction() {}
  ```
- **Constructors:**
  - Provide either a single parameterless `this()` or a single parameterized
    constructor (adding `@disable this();` if needed).
  - Keep constructor parameters to at most 3 (`<= 3`), using them only when
    fields cannot be initialized otherwise (e.g., `const` fields) or for
    math/geometry value types.
  - Otherwise, initialize fields to sane defaults and configure them via
    properties or methods.

## 6. Modules, Packages & Imports
- **No umbrella root `package.d`:** Consumers must import subsystems or modules
  explicitly.
- **No `public import`:** Never use `public import` in `package.d` or any other
  module to re-export symbols.
- **Package layout & `package.d`:**
  - Keep a single-module subsystem as a single `.d` file rather than
    `<pkg>/package.d` (unless it encapsulates an `internal/` directory).
  - Multi-module packages do not require `package.d`; only add `<pkg>/package.d`
    when `<pkg>` itself defines shared top-level types or functions.
- **Internal modules:** Place internal/implementation modules in `internal/`.
  Never mark symbols in `internal/` as `public`; use `package(<root_pkg>):` or
  file-level `private:`.
- **Scoped imports:** Keep file-level imports minimal. Use scoped imports inside
  functions or templates for heavy `std.*` modules (e.g., `std.format`) unless
  multiple functions in the file share the import.
- **String imports:** Keep `import("...")` resource declarations centralized in
  dedicated `assets.d` or `internal/assets.d` modules.

## 7. Memory & Testing Idioms
- **Hot paths vs GC:** Reuse buffers (`Appender`, inline fixed-capacity structs,
  or reusable containers) in hot loops; GC allocation is acceptable for
  cold-path object graph construction, models, and UI/event strings.
- **Unit tests:** Do not define per-module `version (unittest) void main()`
  entry points; write `unittest` blocks to run under a shared test runner.