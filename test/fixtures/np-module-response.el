;; Fixture: np (module) hover - WORKING CASE
;; This response represents what happens when hovering over 'np' import
;; Expected: Shows full module documentation (correct behavior)

(defvar np-module-response
  (lsp-make-hover
    :contents (vector
               ;; Item 1: Module documentation with markdown
               (lsp-make-marked-string
                 :language "markdown"
                 :value "# NumPy

Provides
  1. An array object of arbitrary homogeneous items
  2. Fast mathematical operations over arrays
  3. Linear algebra and Fourier transform
  4. Random number generation

## Installation

```bash
pip install numpy
```

## Basic Usage

```python
import numpy as np
a = np.array([1, 2, 3])
```

## Key Features

- **N-dimensional arrays**: Fast and space-efficient
- **Mathematical functions**: Comprehensive set
- **Broadcasting**: Powerful array operations
- **Integration**: Works with SciPy, Matplotlib, etc.

See https://numpy.org/doc/stable/ for full documentation."))
    :range (lsp-make-range
             :start (lsp-make-position :line 0 :character 4)
             :end (lsp-make-position :line 0 :character 6))))

"Fixture for NumPy module hover documentation.")
