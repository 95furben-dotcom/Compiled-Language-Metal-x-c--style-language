# Compiled Language

A small compiled programming language with a C-style syntax, built on top of LLVM. Source files (`.cl`) are tokenized, parsed into an AST, turned into LLVM IR, compiled to a native object file, and linked into an executable.

> **Status: early work in progress.** The core language compiles and runs. GPU/Metal features are planned and only partly started (see [Roadmap](#roadmap)).

---

## Contents

- [What it looks like](#what-it-looks-like)
- [Language features](#language-features)
- [How the compiler works](#how-the-compiler-works)
- [Getting started](#getting-started)
- [Running your own program](#running-your-own-program)
- [Project layout](#project-layout)
- [Roadmap](#roadmap)
- [Known limitations](#known-limitations)

---

## What it looks like

```c
static int main(){
    vector<int> a = PrimeFactorize(321);

    print("Size: ", a.size());
    for(int i = 0; i < a.size(); i++){
        print(a[i]);
    }
    return 0;
}

static vector<int> PrimeFactorize(int x){
    vector<int> factors;
    while(x % 2 == 0){
        x /= 2;
        factors.push_back(2);
    }
    // ...
    return factors;
}
```

More examples are in [`ProjectFolder/`](ProjectFolder).

---

## Language features

**Types**

`bool`, `char`, `uchar`, `short`, `ushort`, `int`, `uint`, `long`, `ulong`, `float`, `double`, `void`, plus `string` and a growable `vector<T>`.

**Control flow**

`if` / `else`, `while`, `for`, `break`, `continue`, `return`.

**Declarations**

- Functions, with the `static` specifier
- Global (static) variables with compile-time constant initializers
- `struct` and `namespace`

**Built-ins**

- `print(...)` prints any number of primitive values and strings
- `vector<T>` supports `push_back(x)`, `size()` and `[]` indexing
- Arithmetic, comparison and assignment operators, including compound ones such as `/=` and `*=`

**Reserved for GPU work**

The keywords `_gpu`, `kernel` and `inline`, and a `const` specifier, are recognized by the tokenizer and parser. Kernel definitions are parsed and collected, but see [Known limitations](#known-limitations).

---

## How the compiler works

```text
 .cl source
     │
     ▼
 Tokenizer        →  list of tokens
     │
     ▼
 AST Parser       →  abstract syntax tree
     │
     ▼
 Symbol Scanner   →  functions, structs, static variables, kernels
     │
     ▼
 LLVM Builder     →  LLVM IR  →  object file (.o)
     │
     ▼
 system `cc`      →  executable, which is then run
```

While compiling, debug files are written so you can inspect each stage: tokens, the AST, the symbol table and the generated LLVM IR.

---

## Getting started

### Requirements

- A C++23 compiler (recent Clang or GCC)
- CMake 3.20 or newer
- LLVM, with its CMake config files available
- A C compiler available as `cc` (used for linking)

On macOS the build script finds LLVM through Homebrew:

```bash
brew install llvm cmake
```

### Build

From the project root:

```bash
mkdir -p .cache ProjectFolder/.cache

cmake -B .cache/build \
  -DLLVM_DIR="$(brew --prefix llvm)/lib/cmake/llvm" \
  -DCMAKE_CXX_FLAGS="-DLLVM_DISABLE_ABI_BREAKING_CHECKS=1"

cmake --build .cache/build
```

On Linux, point `-DLLVM_DIR` at your LLVM install instead (for example `/usr/lib/llvm-18/lib/cmake/llvm`).

### Run

Always run from the project root, because the compiler uses relative paths:

```bash
./.cache/build/my_program
```

This compiles `ProjectFolder/prime-factorizer.cl`, links it, and runs the result.

### VS Code shortcut

The repository includes a VS Code task, **build and run**, that runs `.vscode/compiler.sh` and does all of the steps above (macOS with Homebrew).

---

## Running your own program

The source file to compile is currently set inside `main.cpp`:

```cpp
std::string fileconts = ReadFile("ProjectFolder/prime-factorizer.cl");
```

To compile a different file:

1. Put your `.cl` file in `ProjectFolder/`.
2. Change the path in that line of `main.cpp`.
3. Rebuild and run.

A minimal program:

```c
static int main(){
    print("Hello from Metal\n");
    return 0;
}
```

---

## Project layout

```text
.
├── main.cpp              # Entry point: runs every compiler stage
├── CMakeLists.txt        # Build configuration (finds LLVM)
├── FileHandler.hpp       # File read/write helpers
├── Vartype.hpp           # Language types (primitives, structs, vectors, pointers)
├── Tokenizer/            # Source text → tokens
├── ASTParser/            # Tokens → AST (expressions, bodies, specifiers, debug printers)
├── LLVMParser/           # AST → LLVM IR
│   ├── Symbolscanner/    #   Collects functions, structs, statics, kernels
│   └── FunctionBuilder/  #   Statements, function bodies, vector operations
├── ProjectFolder/        # Example programs (.cl)
└── .vscode/              # Build-and-run task for VS Code
```

### Example programs

| File | What it shows |
| ---- | ------------- |
| `main.cl` | Creating a `vector` and pushing a value |
| `printf-example.cl` | `for` loop and printing floats |
| `val-print-example.cl` | Printing a negative `short` |
| `prime-factorizer.cl` | Functions, `while` / `for`, vectors |
| `goal-current.cl` | The language feature currently being worked on |
| `goal.cl` | The long-term target, including GPU vectors and kernels |

---

## Roadmap

`ProjectFolder/goal.cl` shows where the language is heading:

- [x] Tokenizer, AST parser, LLVM code generation
- [x] Primitive types, operators, control flow, functions
- [x] `vector<T>` with `push_back`, `size()` and indexing
- [x] Static (global) variables
- [ ] GPU-stored data (`_gpu vector<T>`)
- [ ] `kernel` functions that run on the GPU (Metal), with a built-in `id` index and automatic bounds checking
- [ ] Better error messages and a command-line interface

---

## Known limitations

- The input file is hard-coded in `main.cpp`; there is no command-line argument yet.
- `kernel` and `_gpu` are parsed, but the source contains no GPU code generation yet.
- Operators only work on primitive types.
- Several constructs report "not implemented yet" during code generation.
- The build and run steps have been set up for macOS with Homebrew LLVM; other platforms may need manual CMake settings.
- Some example programs (such as `goal.cl`) describe planned features and will not compile yet.
