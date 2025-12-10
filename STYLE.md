# Hyprcontrol Coding Style

This document defines the coding style for the hyprcontrol project, based on
Jens Gustedt's "Modern C" principles and conventions.

## Philosophy

> "All C code must be readable." — Gustedt, Modern C

Code serves two purposes:
1. Instructions for the compiler
2. Documentation for humans (maintainers, users, collaborators)

Our constraints:
- **80 columns × 30 lines** — the "window" of visibility
- **Short-term memory is limited** — minimize what must be memorized
- **Style is culture, not taste** — consistency within the project matters

## Formatting

### Line Length and Indentation
- **80 characters** maximum per line
- **4 spaces** for indentation (no tabs)
- Automated via `.clang-format`

### Braces
- **Prefix notation**: opening `{` at end of line (K&R style)
```c
int main(int argc, char *argv[]) {
    if (condition) {
        do_something();
    }
    return 0;
}
```

### Spacing
- Type modifiers/qualifiers **bind left**: `char *ptr`, `char const *p`
- Function `()` **binds left**: `foo()` not `foo ()`
- Keywords **separated**: `if (condition)` not `if(condition)`
- Ternary operators: spaces around `?` and `:`
  ```c
  int x = (a > b) ? a : b;
  ```
- Punctuation (`:`, `;`, `,`): no space before, space or newline after

### Type Qualifiers
- **Always place qualifiers RIGHT of what they qualify**
```c
char const *ptr;           // pointer to const char
char *const ptr;           // const pointer to char
char const *const ptr;     // const pointer to const char

void process(size_t const n, double const matrix[n][n]);
```

Read right-to-left: "ptr is a pointer to const char"

## Naming Conventions

### Technical Rules

1. **No identifier pollution**: expose only API interfaces
2. **Conforming names**: avoid reserved identifiers
   - No leading underscore + uppercase/underscore (`_Foo`, `__bar`)
   - No all-caps unless it's a macro
   - No identifiers ending in `_t` (reserved for POSIX types)
   - Avoid `str*`, `E*`, standard library prefixes

3. **Use prefixes for public APIs** to avoid conflicts
   ```c
   // Good: prefixed API
   hc_window_create()
   hc_volume_set()

   // Bad: generic names
   window_create()
   set_volume()
   ```

### Semantic Rules

**"Naming is a creative act."** — Gustedt

Different identifiers serve different purposes:

#### Type Names — Identify Concepts
```c
struct window;           // concept: a window
struct audio_sink;       // concept: audio output device
enum layer;              // concept: Wayland layers
```

#### Constants — Identify Artifacts
```c
#define HC_LAYER_OVERLAY 3
#define HC_DEFAULT_WIDTH 300
size_t const MAX_SINKS = 16;
```

#### Variables — Identify State
```c
bool initialized = false;
size_t active_sink_count = 0;
```

#### Functions — Identify Actions (use verbs)
```c
void hc_window_create(void);
void hc_volume_set(double level);
bool hc_audio_init(void);
double hc_volume_get(void);
```

### Scope-Based Naming

**File scope (global) identifiers**: Must be comprehensive and prefixed
```c
void hc_window_show(void);           // API function
struct hc_audio_sink;                // API type
```

**Local identifiers**: Can be terse when declaration is in view
```c
for (size_t i = 0; i < n; i++) {     // loop counter
    double x = matrix[i];             // local variable
}
```

**Parameter names**: Descriptive, avoid macro conflicts
```c
// Good
void process(size_t n, double values[n]);

// Bad (could conflict with macros)
void process(size_t N, double strip[N]);
```

### Member Names

Prefix struct/union members to avoid macro conflicts:
```c
struct audio_sink {
    char const *name;        // not 'name' alone
    double volume_level;     // not 'level' alone
    bool is_muted;          // not 'muted' alone
};
```

## Modern C Features

Follow C11/C17/C23 standards:
- Use `bool`, `true`, `false` from `<stdbool.h>`
- Use `size_t` for sizes, never raw `int`
- Use designated initializers
- Use VLAs judiciously (when size is bounded)
- Prefer `_Static_assert` for compile-time checks

```c
#include <stdbool.h>
#include <stddef.h>

bool hc_volume_set(size_t const sink_id, double const level) {
    _Static_assert(sizeof(double) >= 4, "need at least 32-bit floats");

    if (level < 0.0 || level > 1.0) {
        return false;
    }

    // implementation...
    return true;
}
```

## Internationalization

- **Project language**: English (for this project)
- **Identifiers**: Use Unicode if beneficial for domain (math symbols, etc.)
- **Rule**: Only use characters that map to themselves in Unicode Normalization Form C
- **Avoid**: Mixing similar glyphs from different scripts (Latin A vs Greek Alpha)

## Comments

- Prefer self-documenting code over comments
- When needed, explain **why**, not **what**
```c
// Bad
i++;  // increment i

// Good
// Skip header row
i++;

// Better: self-documenting
size_t first_data_row = 1;
```

## Header Guards

Use `#pragma once` (widely supported, simpler than traditional guards)
```c
#pragma once

// header contents
```

## File Organization

```
src/
├── main.c           // Entry point
├── window.h/c       // Window management
├── volume.h/c       // Volume UI widget
└── audio.h/c        // Audio backend (wpctl)
```

Each `.c` file should have a corresponding `.h` for its public interface.

## References

- Gustedt, Jens. *Modern C*. Manning Publications, 2019.
  https://inria.hal.science/hal-02383654v2/file/modernC.pdf
- Linux Kernel Coding Style: https://www.kernel.org/doc/html/latest/process/coding-style.html
- C23 Standard (when relevant)

---

*This is a living document. Consistency matters more than perfection.*
