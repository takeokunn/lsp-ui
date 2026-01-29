# LSP Response Fixtures for Issue #688

This directory contains mock LSP hover responses representing different scenarios for testing the content detection algorithm.

## Fixture Files

### np-module-response.el
**Scenario**: Working case - `np` module hover shows full documentation
**Expected Classification**: Documentation
**Characteristics**: Long text (> 200 chars), markdown formatting, headers

### np-array-response.el
**Scenario**: Bug case - `np.array` function hover currently shows only signature
**Expected Classification**: Should show documentation (not just signature)
**Characteristics**: May have language property on all items, mixed signature + doc

### np-array-sum-response.el
**Scenario**: Method hover on `np.ndarray.sum`
**Expected Classification**: Documentation with method signature
**Characteristics**: Medium length, parameter descriptions

### all-code-language-response.el
**Scenario**: Edge case - ALL items have language property (current filter fails)
**Expected Classification**: Should detect longest item as documentation
**Characteristics**: Multiple items with language: "python"

### mixed-markdown-code-response.el
**Scenario**: Mixed markdown and code blocks
**Expected Classification**: Documentation with code examples
**Characteristics**: Contains ``` code blocks, parameter lists

## Format

Each fixture file contains an Elisp variable with the mock LSP Hover response structure:

```elisp
(defvar fixture-name
  (lsp-make-hover
    :contents [ ... ]
    :range (lsp-make-range ...)))
```

## Usage

Load fixtures in tests:
```elisp
(load-file "test/fixtures/np-module-response.el")
(lsp-ui-doc--extract (lsp-hover-contents fixture-name))
```
