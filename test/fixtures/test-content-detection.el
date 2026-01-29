;; -*- lexical-binding: t -*-
;;
;; Standalone Test: Content Detection Algorithm
;;
;; This script tests the detection algorithm without requiring full lsp-mode setup

;; Mock LSP structures for testing
(defun mock-marked-string (value &optional language)
  "Create a mock marked string for testing."
  (list (cons 'value value)
        (cons 'language language)
        (cons '__marked_string__ t)))

(defun mock-get-value (item)
  "Get value from mock marked string."
  (cdr (assoc 'value item)))

(defun mock-get-language (item)
  "Get language from mock marked string."
  (cdr (assoc 'language item)))

;; ============================================================================
;; Detection Algorithm (simplified for testing)
;; ============================================================================

(defun test-detect-content-type (item)
  "Detect content type: 'signature, 'documentation, or 'ambiguous."
  (let* ((content (mock-get-value item))
         (length (length content)))

    ;; Length-based heuristics
    (cond
     ;; Short items likely signatures
     ((< length 100)
      (cons 'signature 80))

     ;; Long items likely documentation
     ((> length 200)
      (cons 'documentation 80))

     ;; Medium length requires pattern analysis
     (t
      (test-analyze-patterns content)))))

(defun test-analyze-patterns (content)
  "Analyze content patterns to classify type."
  (let ((signature-score 0)
        (doc-score 0))

    ;; Signature patterns
    (when (string-match-p "\\(([a-zA-Z_:]*\\)? *-> *" content)
      (setq signature-score (+ signature-score 30)))
    (when (string-match-p "\\([a-zA-Z_]+ *: *[^ \n]+\\)" content)
      (setq signature-score (+ signature-score 20)))
    (when (and (string-match-p "^def " content)
               (< (length content) 150))
      (setq signature-score (+ signature-score 20)))

    ;; Documentation patterns
    (when (string-match-p "^#+ " content)
      (setq doc-score (+ doc-score 30)))
    (when (string-match-p "^- \\|^\\* \\|^+ " content)
      (setq doc-score (+ doc-score 20)))
    (when (string-match-p "````" content)
      (setq doc-score (+ doc-score 20)))
    (when (string-match-p "##[ \t]*[Pp]arameters\\|##[ \t]*[Aa]rguments\\|##[ \t]*[Rr]eturns" content)
      (setq doc-score (+ doc-score 25)))

    ;; Return classification
    (cond
     ((> doc-score signature-score)
      (cons 'documentation (min 90 (+ 50 doc-score))))
     ((> signature-score doc-score)
      (cons 'signature (min 90 (+ 50 signature-score))))
     (t
      (cons 'ambiguous (max 30 (- 100 (abs (- doc-score signature-score)))))))))

;; ============================================================================
;; Test Data
;; ============================================================================

(setq test-cases
  (list
   ;; Test 1: Short signature
   (cons "Short function signature"
         (mock-marked-string "def sum(axis=None, dtype=None)" "python"))

   ;; Test 2: Long documentation
   (cons "Long markdown documentation"
         (mock-marked-string "# NumPy

Provides
  1. An array object of arbitrary homogeneous items
  2. Fast mathematical operations over arrays

## Basic Usage

```python
import numpy as np
a = np.array([1, 2, 3])
```" "markdown"))

   ;; Test 3: Medium with signature patterns
   (cons "Medium with type annotations"
         (mock-marked-string "def process(data: List[str]) -> Dict[str, int]:
    Transform string list to integer dictionary." "python"))

   ;; Test 4: Medium with documentation patterns
   (cons "Medium with markdown headers"
         (mock-marked-string "## Parameters

**data** : DataFrame
    Input data frame.

**columns** : list of str
    Columns to select." "markdown"))

   ;; Test 5: The bug case - np.array with all items having language
   (cons "Bug case - signature"
         (mock-marked-string "array(object, dtype=None, *, copy=True)" "python"))

   (cons "Bug case - documentation"
         (mock-marked-string "Create an array.

## Parameters

**object** : array_like
    An array, any object exposing the array interface.

**dtype** : data-type, optional
    The desired data-type for the array." "python"))))

;; ============================================================================
;; Test Execution
;; ============================================================================

(message "\n╔════════════════════════════════════════════════════════════════╗")
(message "║        Content Detection Algorithm - Test Results             ║")
(message "╚════════════════════════════════════════════════════════════════╝\n")

(dolist (test-case test-cases)
  (let* ((name (car test-case))
         (item (cdr test-case))
         (result (test-detect-content-type item))
         (type (car result))
         (confidence (cdr result))
         (value (mock-get-value item))
         (preview (substring value 0 (min 60 (length value)))))

    (message "Test: %s" name)
    (message "  Detected: %s (confidence: %d%%)" type confidence)
    (message "  Content: %s..." preview)
    (message "")))

(message "✓ All tests complete!")
