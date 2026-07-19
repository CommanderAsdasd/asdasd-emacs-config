(defun asdasd-ux-text-obfuscate-tokens ()
  "randomly change letter to letter and number to number in selected region, preserving structure of token"
  (interactive)
  (let ((start (region-beginning))
        (end (region-end))
        (result ""))
    (save-excursion
      (goto-char start)
      (while (< (point) end)
        (let ((char (char-to-string (char-after))))
          (cond
           ((and (>= (char-after) ?a) (<= (char-after) ?z))
            (setq result (concat result (char-to-string (+ ?a (random 26))))))
           ((and (>= (char-after) ?A) (<= (char-after) ?Z))
            (setq result (concat result (char-to-string (+ ?A (random 26))))))
           ((and (>= (char-after) ?0) (<= (char-after) ?9))
            (setq result (concat result (char-to-string (+ ?0 (random 10))))))
           (t
            (setq result (concat result char))))
          (forward-char)))
      (delete-region start end)
      (insert result))))

(defun asdasd-ux-text-increment-number-at-point ()
  "Increment the number at point by 1."
  (interactive)
  (save-excursion
    (skip-chars-backward "0-9")
    (if (looking-at "[0-9]+")
        (let* ((num (string-to-number (match-string 0))))
          (replace-match (number-to-string (1+ num))))
      (error "No number at point"))))


(defun asdasd-ux-keys-delete-horizontal-space-insert-one ()
  "Delete all and insert one trailing whitespace between START and END."
  (interactive)
  (delete-horizontal-space)
  (insert " "))


(defun asdasd-ux-text-process-buffer-fields (keep-first? predicate)
  "Process fields in buffer, keeping first field if KEEP-FIRST?, 
   filtering based on PREDICATE if provided"
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (while (not (eobp))
      (let* ((line (buffer-substring-no-properties
                    (point-at-bol) (point-at-eol)))
             (fields (split-string line))
             (process-line t))
        (when predicate
          (setq process-line (funcall predicate fields)))
        
        (when (and process-line (> (length fields) 1))
          (delete-region (point-at-bol) (point-at-eol))
          (insert (if keep-first?
                     (car fields)
                   (mapconcat #'identity
                             (cdr fields)
                             " "))))
        (forward-line)))))
;; (defun asdasd-ux-keys-copy-keybind-as-kill ()
;;   )

(defun asdasd-ux-text-split-on-substring (substring)
  (interactive "MSplit on:\n")
  (replace-string substring (concat (if current-prefix-arg nil substring) "\n") nil (region-beginning) (region-end)))

(defun asdasd-ux-text-flush-blank-lines ()
  ""
  (interactive)
  (flush-lines "^\\s-*$" nil nil t)
  )

(defun perform-action-on-regexp-matches (regexp action)
  "Perform ACTION on each regexp match in the current buffer."
  (interactive "sRegexp: \naFunction:")
  (let ((start (point-min)))
    (while (re-search-forward regexp nil t)
      (funcall action))))

(defun asdasd-ux-text-ffap-region-dwim ()
  "if region is active finds file from it"
  (interactive)
  (if (use-region-p)
      (find-file (buffer-substring-no-properties (region-beginning) (region-end)))
      (ffap)))

(use-package emacs
  :bind*
  ("M-J" . join-line)
  ("M-W" . asdasd-ux-text-copy-to-other-window)
  ("C-c p U" . thing-copy-url)
  ("C-c p u" . browse-url-at-point)
  ("C-c p f" . asdasd-ux-text-ffap-region-dwim)
  ("C-c p F" . browse-url-of-file)
  ("C-x x v" . visual-line-mode)
  ("C-;" . comment-line)
  ("C-M-;" . whole-line-or-region-comment-dwim)
  ("C-M-S-d" . backward-kill-sexp)
  ("C-c C-o" . fixup-whitespace)
  (:map isearch-mode-map ("C-S-w" . kill-isearch-match)
        ("M-S-w" . copy-isearch-match))
  :custom
  (default-input-method 'russian-computer)
  (custom-require-spaces nil)
  (bidi-paragraph-direction 'left-to-right)
  (bidi-inhibit-bpa t)
  (require-final-newline nil)
  (mode-require-final-newline nil)
  
  :config (electric-pair-mode t)
  (delete-selection-mode 1)
  (setq-default buffer-file-coding-system 'utf-8-unix))




(defun asdasd-ux-text-yank-around-region (text-region text-beginning text-end)
"wraps TEXT-REGION in two last elements (TEXT-BEGINNING TEXT-END) of kill-ring "
(interactive (list (buffer-substring (region-beginning) (region-end))
                   (car kill-ring)
                   (cadr kill-ring)))
             
(delete-region (region-beginning) (region-end))
(insert text-beginning)
(insert text-region)
(insert text-end))



(defun asdasd-ux-text-copy-to-other-window ()
  ""
  (interactive)
  (save-excursion (kill-new (buffer-substring-no-properties (region-beginning) (region-end)))
                  (other-window 1)
                  (yank)
                  (other-window -1))
  )


(use-package whole-line-or-region
  :config
  )

(use-package unfill
:config )
 
(defun asdasd-ux-text-starize (text)
  (concat "*" text "*"))
;; (use-package thing-edit
;;   :preface (add-to-list 'load-path (expand-file-name "thing-edit" user-packages))
;;   :bind* ("M-W" . thing-copy-to-line-end)
;;   )

(use-package keyboard-converter)

(provide 'asdasd-ux-text)
