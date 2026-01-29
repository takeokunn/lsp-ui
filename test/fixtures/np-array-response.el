;; Fixture: np.array (function) hover - BUG CASE from Issue #688
;; This response represents what python-lsp-server returns for np.array
;; Current behavior: Shows only signature in minibuffer
;; Expected behavior: Show full documentation with signature

(defvar np-array-response
  (lsp-make-hover
    :contents (vector
               ;; Item 1: Function signature (has language: "python")
               (lsp-make-marked-string
                 :language "python"
                 :value "array(object, dtype=None, *, copy=True, order='K', subok=False, ndmin=0, like=None)")

               ;; Item 2: Full documentation (may also have language: "python")
               (lsp-make-marked-string
                 :language "python"
                 :value "Create an array.

## Parameters

**object** : array_like
    An array, any object exposing the array interface, an object whose
    __array__ method returns an array, or any (nested) sequence.

**dtype** : data-type, optional
    The desired data-type for the array. If not given, then the type will
    be determined as the minimum type required to hold the objects in the
    sequence.

**copy** : bool, optional
    If true (default), then the object is copied. Otherwise, a copy will
    only be made if __array__ returns a copy, if obj is a nested sequence,
    or if a copy is needed to satisfy any of the other requirements
    (dtype, order, etc.).

**order** : {'K', 'A', 'C', 'F'}, optional
    Specifies the memory layout of the result.

## Returns

**out** : ndarray
    An array object satisfying the specified requirements.

## Examples

```python
>>> np.array([1, 2, 3])
array([1, 2, 3])
>>> np.array([1, 2, 3], dtype=complex)
array([ 1.+0.j,  2.+0.j.,  3.+0.j])
```"))

    :range (lsp-make-range
             :start (lsp-make-position :line 1 :character 8)
             :end (lsp-make-position :line 1 :character 13))))

"Fixture for np.array function hover - demonstrates the bug where signature is shown instead of documentation.")
