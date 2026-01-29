;; Fixture: ALL items have language property - EDGE CASE
;; This represents the problematic case where current filter fails
;; Current behavior: (cdar groups) returns empty/incorrect when ALL items have language
;; Expected: Use longest-item heuristic to select documentation

(defvar all-code-language-response
  (lsp-make-hover
    :contents (vector
               ;; Item 1: Short signature (has language)
               (lsp-make-marked-string
                 :language "python"
                 :value "def sum(axis=None, dtype=None, out=None, keepdims=False)")

               ;; Item 2: Longer documentation (also has language)
               (lsp-make-marked-string
                 :language "python"
                 :value "Return the sum of the array elements over the given axis.

## Parameters

**axis** : None or int or tuple of ints, optional
    Axis or axes along which a sum is performed.

**dtype** : dtype, optional
    The type of the returned array and of the accumulator in which
    the elements are summed.

**out** : ndarray, optional
    Alternative output array in which to place the result.

**keepdims** : bool, optional
    If this is set to True, the axes which are reduced are left
    in the result as dimensions with size one.

## Returns

**sum_along_axis** : ndarray
    An array with the same shape as a, with the specified axis removed.
    If a is a 0-d array, or if axis is None, a scalar is returned.")

               ;; Item 3: Examples (also has language)
               (lsp-make-marked-string
                 :language "python"
                 :value "## Examples

```python
>>> np.sum([0.5, 1.5])
2.0
>>> np.sum([0.5, 0.7, 0.2, 1.5], dtype=np.int32)
2
>>> np.sum([[0, 1], [0, 5]])
6
```"))

    :range (lsp-make-range
             :start (lsp-make-position :line 5 :character 15)
             :end (lsp-make-position :line 5 :character 18))))

"Fixture demonstrating edge case where ALL items have language property.
Current filter logic would fail because (cdar groups) returns wrong group.
Longest-item heuristic should select Item 2 (the documentation).")
