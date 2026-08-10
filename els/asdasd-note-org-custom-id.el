;; folg-1b affixation issue - I can't separate candidate from it's description to move to it

(defvar my/org-custom-id-hash-table (make-hash-table :test #'equal))

(defun my/org-custom-id-annotation-function (candidate)
  (when-let (value (gethash candidate my/org-custom-id-hash-table))
    (format "  %s" value)))

(defun my/org-custom-id-affixation-function (candidates) ;; folg-1 affixation is adding affix to candidates - not used now, everything put into completion candidate in (folg-1a1)
  (let ((affixated '()))
    (dolist (candidate candidates)
      (let ((candidate-heading (gethash candidate my/org-custom-id-hash-table)))
        (push (list candidate
                  " "                  
                  (format "%s " candidate-heading)
                  )
            affixated)))
    affixated))



(defun my/org-custom-id-candidates (string pred action) ;;; folg-1a candidates takes string and returns candidates from collection
  (if (eq action 'metadata)
      '(metadata
        ;; (annotation-function . my/org-custom-id-annotation-function)
        ;; (affixation-function . my/org-custom-id-affixation-function)
        ;; (category . custom-id)
        )
    (let ((completion-result (complete-with-action
                              action
                              (mapcar
                               '(lambda (cand)
                                  (message cand)
                                  (format "%s==%s" cand
                                          (gethash cand my/org-custom-id-hash-table)))
                               (hash-table-keys my/org-custom-id-hash-table)) ;; folg-1a1 hash collection mapcarred to concat id with node text
                              string
                              pred)))
      completion-result))) ;; folg-1b1 I need somehow decouple id result from node text. Options are store separately or find funciton - decoupled adding (folg-1b1b)


(defun my/org-custom-id-fill-candidates () ; folg- fill must be 
  "Return all CUSTOM_ID values in current Org buffer."
  (let (ids)
    (org-with-wide-buffer
     (org-map-entries
      (lambda ()
        (let ((id (org-entry-get (point) "CUSTOM_ID"))
              (heading (substring-no-properties (org-get-heading))))
          (when id
            (puthash heading id my/org-custom-id-hash-table))))))
    my/org-custom-id-hash-table)) ;; folg-1a1a collection used in mapcar filled by my/org-custom-id-fill-candidates



(defun my/org-completing-read-custom-id () ;; folg- top-level function to autocomplete custom ids
  "Read a CUSTOM_ID from current Org buffer."
  (my/org-custom-id-fill-candidates) ;; folg-1b1a potential change candidate - make it store full string like #(id . id + org heading) and remove concatenation somewhere
  (completing-read
   "CUSTOM_ID: "
   #'my/org-custom-id-candidates ;; folg-1b1a1 remove concatenation from function returning candidates?
   ))

(defun my/org-goto-custom-id (custom-id)
  "Jump to heading with CUSTOM-ID."
  (interactive
   (list (replace-regexp-in-string "^.*==" "" (my/org-completing-read-custom-id)))) ; folg-1b1b eventually filtered out heading text here. TODO think of better solution
  (let ((pos (org-find-property "CUSTOM_ID" custom-id))) 
    (when pos
      (goto-char pos) 
      (org-show-context)
      (org-show-entry)
      (org-reveal))))

(defun my/org-set-custom-id (custom-id-value)
  "Insert CUSTOM-ID-VALUE annotated with headings"
  (interactive
   (list (replace-regexp-in-string "^.*==" "" (my/org-completing-read-custom-id))))
  (org-set-property "CUSTOM_ID" custom-id-value))



