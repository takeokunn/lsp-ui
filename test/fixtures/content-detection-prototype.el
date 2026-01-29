;; -*- lexical-binding: t -*-
;;
;; Prototype: Content Detection Algorithm for Issue #688
;;
;; This file contains prototype implementations of:
;; - lsp-ui-doc--detect-content-type: Classify items as signature/docs
;; - lsp-ui-doc--analyze-patterns: Pattern matching for classification
;; - lsp-ui-doc--fallback-longest: Longest-item fallback heuristic
;;
;; These are PROTOTYPE functions for testing and validation.
;; Production implementation will be in lsp-ui-doc.el

(require 'lsp-mode)

;;; ============================================================================
;;; Content Type Detection
;;; ============================================================================

(defun lsp-ui-doc--detect-content-type (item)
  "Detect content type of ITEM: 'signature, 'documentation, or 'ambiguous.

Returns (TYPE . CONFIDENCE) where:
  TYPE is one of: 'signature, 'documentation, 'ambiguous
  CONFIDENCE is 0-100 indicating classification certainty

Algorithm (from requirements):
1. Length heuristics:
   - < 100 chars → likely signature (80% confidence)
   - > 200 chars → likely documentation (80% confidence)
   - 100-200 chars → requires pattern analysis
2. Pattern analysis for medium-length items
3. Return type with confidence score"
  (let* ((content (cond
                   ((stringp item) item)
                   ((lsp-marked-string? item)
                    (lsp:marked-string-value item))
                   (t "")))
         (language (when (lsp-marked-string? item)
                     (lsp:marked-string-language item)))
         (length (length content)))

    ;; Step 1: Length-based heuristics
    (cond
     ;; Short items likely signatures
     ((< length 100)
      (cons 'signature 80))

     ;; Long items likely documentation
     ((> length 200)
      (cons 'documentation 80))

     ;; Medium length requires pattern analysis
     (t
      (lsp-ui-doc--analyze-patterns content language)))))

;;; ============================================================================
;;; Pattern Analysis
;;; ============================================================================

(defun lsp-ui-doc--analyze-patterns (content language)
  "Analyze CONTENT patterns to classify as signature or documentation.

Returns (TYPE . CONFIDENCE) where TYPE is 'signature or 'documentation.

Pattern scoring:
- Signature indicators (+30 points each):
  * Type annotations with -> arrow
  * Parameter lists with (name: type)
  * Function signature patterns

- Documentation indicators (+20 points each):
  * Markdown headers (## ###)
  * List items (- * +)
  * Code blocks (```)
  * Parameter sections (Parameters, Args, Returns)

Higher score determines type, with 50 base confidence."
  (let ((signature-score 0)
        (doc-score 0))

    ;; Check for signature patterns
    (when (string-match-p "\\(([a-zA-Z_:]*\\)? *-> *" content)
      ;; Has return type annotation (e.g., -> str, -> None)
      (setq signature-score (+ signature-score 30)))

    (when (string-match-p "\\([a-zA-Z_]+ *: *[^ \n]+\\)" content)
      ;; Has type annotations (e.g., name: str, x: int)
      (setq signature-score (+ signature-score 20)))

    (when (and (string-match-p "^def " content)
               (< (length content) 150))
      ;; Function definition line
      (setq signature-score (+ signature-score 20)))

    ;; Check for documentation patterns
    (when (string-match-p "^#+ " content)
      ;; Has markdown headers
      (setq doc-score (+ doc-score 30)))

    (when (string-match-p "^- \\|^\\* \\|^+ " content)
      ;; Has markdown lists
      (setq doc-score (+ doc-score 20)))

    (when (string-match-p "````" content)
      ;; Has markdown code blocks
      (setq doc-score (+ doc-score 20)))

    (when (string-match-p "##[ \t]*[Pp]arameters\\|##[ \t]*[Aa]rguments\\|##[ \t]*[Rr]eturns" content)
      ;; Has parameter/return sections
      (setq doc-score (+ doc-score 25)))

    (when (string-match-p "[Ee]xamples?\\|[Nn]otes\\|[Ss]ee also" content)
      ;; Has example/reference sections
      (setq doc-score (+ doc-score 15)))

    ;; Determine classification with confidence
    (let ((difference (abs (- doc-score signature-score))))
      (cond
       ;; Clear documentation signature
       ((> doc-score signature-score)
        (cons 'documentation (min 90 (+ 50 doc-score))))

       ;; Clear signature signature
       ((> signature-score doc-score)
        (cons 'signature (min 90 (+ 50 signature-score))))

       ;; Ambiguous (scores similar)
       (t
        (cons 'ambiguous (max 30 (- 100 difference))))))))

;;; ============================================================================
;;; Longest-Item Fallback Heuristic
;;; ============================================================================

(defun lsp-ui-doc--fallback-longest (items)
  "Select best item from ITEMS using longest-item heuristic.

Algorithm:
1. Calculate length of each item
2. Sort by length (descending)
3. If longest is 2x longer than second longest → use it alone
4. If lengths are similar (< 2x difference) → concatenate top 2

Returns selected content string."
  (cond
   ;; Empty list
   ((not items)
    "")

   ;; Single item
   ((= (length items) 1)
    (lsp:marked-string-value (aref items 0)))

   ;; Multiple items: apply heuristic
   (t
    (let* ((item-with-lengths
            (mapcar (lambda (item)
                      (let ((value (lsp:marked-string-value item)))
                        (cons item (length value))))
                    (append items nil)))
           (sorted (sort item-with-lengths
                        (lambda (a b) (> (cdr a) (cdr b)))))
           (longest (car sorted))
           (second-longest (cadr sorted)))

      (if (and second-longest
               (> (cdr longest) (* 2 (cdr second-longest))))
          ;; Longest is 2x+ longer: use it alone
          (lsp:marked-string-value (car longest))

        ;; Lengths similar: concatenate top 2
        (let ((item1 (car longest))
              (item2 (car second-longest)))
          (concat (lsp:marked-string-value item1)
                  "\n\n"
                  (lsp:marked-string-value item2))))))))

;;; ============================================================================
;;; Testing Functions
;;; ============================================================================

(defun lsp-ui-doc--test-detection ()
  "Test content detection with fixture data.

This function loads each fixture and runs detection on all items,
printing results for validation."
  (interactive)

  (message "=== Content Detection Test ===")

  ;; Test np-module-response
  (when (load "test/fixtures/np-module-response.el" t)
    (let ((contents (lsp-hover-contents np-module-response)))
      (message "\nnp-module-response:")
      (dotimes (i (length contents))
        (let* ((item (aref contents i))
               (result (lsp-ui-doc--detect-content-type item))
               (type (car result))
               (confidence (cdr result))
               (value (lsp:marked-string-value item))
               (preview (substring (or value "") 0 (min 50 (length value)))))
          (message "  Item %d: %s (confidence: %d%%)" (1+ i) type confidence)
          (message "    Preview: %s..." preview))))))

  ;; Test all-code-language-response
  (when (load "test/fixtures/all-code-language-response.el" t)
    (let ((contents (lsp-hover-contents all-code-language-response)))
      (message "\nall-code-language-response:")
      (dotimes (i (length contents))
        (let* ((item (aref contents i))
               (result (lsp-ui-doc--detect-content-type item))
               (type (car result))
               (confidence (cdr result))
               (value (lsp:marked-string-value item))
               (preview (substring (or value "") 0 (min 50 (length value)))))
          (message "  Item %d: %s (confidence: %d%%)" (1+ i) type confidence)
          (message "    Preview: %s..." preview))))))

  ;; Test longest-item fallback
  (when (load "test/fixtures/all-code-language-response.el" t)
    (let ((contents (lsp-hover-contents all-code-language-response)))
      (message "\nlongest-item fallback test:")
      (let ((result (lsp-ui-doc--fallback-longest contents)))
        (message "  Selected content length: %d chars" (length result))
        (message "  Preview: %s..." (substring result 0 (min 100 (length result)))))))

  (message "\n=== Test Complete ==="))

(provide 'content-detection-prototype)
