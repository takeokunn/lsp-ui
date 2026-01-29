;; Fixture: Mixed markdown and code blocks
;; This represents a typical documentation response with embedded code

(defvar mixed-markdown-code-response
  (lsp-make-hover
    :contents (vector
               (lsp-make-marked-string
                 :language "markdown"
                 :value "# DataFrame.append

Append rows of other to the end of caller, returning a new object.

## Parameters

**other** : DataFrame or Series/dict-like object, or list of these
    The data to append.

**ignore_index** : bool, default False
    If True, the resulting axis will be labeled 0, 1, …, n - 1.

**verify_integrity** : bool, default False
    If True, raise Exception on creating index with duplicates.

**sort** : bool, default False
    Sort columns if the columns of self and other are not aligned.

## Returns

**DataFrame** : A new DataFrame with the appended rows.

## Examples

```python
>>> df = pd.DataFrame([[1, 2], [3, 4]], columns=list('AB'))
>>> df
   A  B
0  1  2
1  3  4

>>> df2 = pd.DataFrame([[5, 6], [7, 8]], columns=list('AB'))
>>> df.append(df2)
   A  B
0  1  2
1  3  4
0  5  6
1  7  8
```"))

    :range (lsp-make-range
             :start (lsp-make-position :line 10 :character 10)
             :end (lsp-make-position :line 10 :character 16))))

"Fixture for documentation with markdown formatting and code blocks.
Should be classified as documentation despite code examples.")
