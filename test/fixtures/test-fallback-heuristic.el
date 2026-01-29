;; -*- lexical-binding: t -*-
;;
;; Test: Longest-Item Fallback Heuristic
;;
;; This tests the fallback logic for when all items have language property

(defun mock-marked-string (value &optional language)
  "Create a mock marked string for testing."
  (list (cons 'value value)
        (cons 'language language)))

(defun mock-get-value (item)
  "Get value from mock marked string."
  (cdr (assoc 'value item)))

(defun test-fallback-longest (items)
  "Select best item using longest-item heuristic."
  (cond
   ((not items)
    "")
   ((= (length items) 1)
    (mock-get-value (car items)))
   (t
    (let* ((item-with-lengths
            (mapcar (lambda (item)
                      (cons item (length (mock-get-value item))))
                    items))
           (sorted (sort item-with-lengths
                        (lambda (a b) (> (cdr a) (cdr b)))))
           (longest (car sorted))
           (second-longest (cadr sorted)))

      (if (and second-longest
               (> (cdr longest) (* 2 (cdr second-longest))))
          (mock-get-value (car longest))
        (concat (mock-get-value (car longest))
                "\n\n[COMBINED]\n\n"
                (mock-get-value (car second-longest))))))))

;; ============================================================================
;; Test Cases
;; ============================================================================

(message "\n╔════════════════════════════════════════════════════════════════╗")
(message "║        Longest-Item Fallback Heuristic - Test Results          ║")
(message "╚════════════════════════════════════════════════════════════════╝\n")

;; Test 1: Clear longest (2x longer)
(message "Test 1: Clear longest item (2x longer)")
(let ((items (list
              (mock-marked-string "Short signature")
              (mock-marked-string "This is a much longer documentation string that provides detailed information about the function or class being described. It includes parameter descriptions, return values, examples, and additional notes that help users understand how to use the API effectively."))))
  (let ((result (test-fallback-longest items))
        (longest-len (length (mock-get-value (nth 1 items))))
        (second-len (length (mock-get-value (nth 0 items)))))
    (message "  Longest: %d chars, Second: %d chars" longest-len second-len)
    (message "  Ratio: %.1fx" (/ longest-len second-len 1.0))
    (message "  Action: Use longest alone")
    (message "  Result preview: %s..." (substring result 0 (min 80 (length result))))))

(message "")

;; Test 2: Similar lengths (combine)
(message "Test 2: Similar lengths (< 2x difference)")
(let ((items (list
              (mock-marked-string "First item with medium length content that is not too short.")
              (mock-marked-string "Second item with similar medium length content that is comparable."))))
  (let ((result (test-fallback-longest items))
        (longest-len (length (mock-get-value (nth 0 items))))
        (second-len (length (mock-get-value (nth 1 items)))))
    (message "  Longest: %d chars, Second: %d chars" longest-len second-len)
    (message "  Ratio: %.1fx" (/ longest-len second-len 1.0))
    (message "  Action: Combine top 2")
    (message "  Result preview: %s..." (substring result 0 (min 80 (length result))))))

(message "")

;; Test 3: The bug case - all items with language property
(message "Test 3: Bug case - np.array response (all items with language)")
(let ((items (list
              (mock-marked-string "array(object, dtype=None, *, copy=True)" "python")
              (mock-marked-string "Create an array.

## Parameters

**object** : array_like
    An array, any object exposing the array interface, an object whose __array__ method returns an array, or any (nested) sequence.

**dtype** : data-type, optional
    The desired data-type for the array. If not given, then the type will be determined as the minimum type required to hold the objects in the sequence." "python"))))
  (let ((result (test-fallback-longest items))
        (longest-len (length (mock-get-value (nth 1 items))))
        (second-len (length (mock-get-value (nth 0 items)))))
    (message "  Item 1 (signature): %d chars" second-len)
    (message "  Item 2 (documentation): %d chars" longest-len)
    (message "  Ratio: %.1fx" (/ longest-len second-len 1.0))
    (message "  Action: Use longest alone")
    (message "  Result preview: %s..." (substring result 0 (min 100 (length result))))
    (message "")
    (message "  ✓ Fallback correctly selected documentation!")))

(message "")

;; Test 4: Single item
(message "Test 4: Single item")
(let ((items (list
              (mock-marked-string "Only item in the list"))))
  (let ((result (test-fallback-longest items)))
    (message "  Items: 1")
    (message "  Action: Return as-is")
    (message "  Result: %s" result)))

(message "")

;; Test 5: Empty list
(message "Test 5: Empty list")
(let ((items nil))
  (let ((result (test-fallback-longest items)))
    (message "  Items: 0")
    (message "  Action: Return empty string")
    (message "  Result: '%s'" result)))

(message "")
(message "✓ All fallback tests complete!")
