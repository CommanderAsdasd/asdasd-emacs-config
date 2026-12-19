(require 'org-agenda)
(require 'button)

(defun dumb-agenda-file-todo-keywords (file)
  "Return the TODO states defined for FILE by Org."
  (with-temp-buffer
    (setq default-directory (file-name-directory file)
          buffer-file-name file)
    (insert-file-contents file)
    (org-mode)
    (copy-sequence org-todo-keywords-1)))

(defun dumb-agenda-todo-regexp (keywords)
  "Return a heading regexp matching KEYWORDS."
  (when keywords
    (concat "^\\*+ +\\(" (regexp-opt keywords) "\\)\\(?:[ \\t]+\\|$\\)")))

(defun dumb-agenda-rg-todos (directory keywords)
  "Return (FILE LINE KEYWORD HEADING) matches under DIRECTORY.
  KEYWORDS are the global TODO states.  Use file-local states when defined."
  (let ((default-directory directory)
        (local-files (make-hash-table :test 'equal))
        (global-re (dumb-agenda-todo-regexp keywords))
        headings
        matches)
    (with-temp-buffer
      (let ((status (process-file "rg" nil t nil "--line-number" "--no-heading"
                                  "--glob" "*.org"
                                  "-e" "^\\*+ +[^[:space:]]+"
                                  "-e" "(?i)^[ \\t]*#\\+(TODO|SEQ_TODO|TYP_TODO):"
                                  ".")))
        (unless (memq status '(0 1))
          (error "rg failed with status %s" status)))
      (goto-char (point-min))
      (while (re-search-forward "^\\(.+\\):\\([0-9]+\\):\\(.*\\)$" nil t)
        (let ((file (expand-file-name (match-string 1) directory))
              (line (string-to-number (match-string 2)))
              (text (match-string 3)))
          (if (string-prefix-p "*" text)
              (push (list file line text) headings)
            (puthash file t local-files)))))
    (maphash (lambda (file _)
               (puthash file
                        (cons t (dumb-agenda-todo-regexp
                                 (dumb-agenda-file-todo-keywords file)))
                        local-files))
             local-files)
    (dolist (item (nreverse headings))
      (pcase-let ((`(,file ,line ,heading) item))
        (let* ((local (gethash file local-files))
               (keyword-re (if local (cdr local) global-re)))
          (when (and keyword-re (string-match keyword-re heading))
            (push (list file line (match-string 1 heading)
                        (substring heading (match-end 0))) matches)))))
    (nreverse matches)))



(defun dumb-agenda-open-rg-todo (button)
  "Open the file and line stored on BUTTON."
  (find-file (button-get button 'file))
  (goto-char (point-min))
  (forward-line (1- (button-get button 'line))))


(defun dumb-agenda-todo (&optional arg)
    "Cycle the current entry, opening an rg result only when needed."
    (interactive "P")
    (let ((file (org-get-at-bol 'howm-file))
          (line (org-get-at-bol 'howm-line)))
      (when (and file (not (org-get-at-bol 'org-hd-marker)))
        (let ((marker (with-current-buffer (find-file-noselect file)
                        (save-excursion
                          (goto-char (point-min))
                          (forward-line (1- line))
                          (unless (org-at-heading-p)
                            (user-error "Heading moved; refresh the agenda"))
                          (point-marker))))
              (inhibit-read-only t))
          (add-text-properties (line-beginning-position) (line-end-position)
                               (list 'org-marker marker 'org-hd-marker marker))))
      (org-agenda-todo arg)))

(defun dumb-agenda-insert-rg-todos (directory keywords)
  "Insert agenda-formatted TODOs found under DIRECTORY with KEYWORDS."
  (insert (propertize "TODOs found by rg" 'face 'org-agenda-structure) "\n")
  (let ((org-prefix-format-compiled org-prefix-format-compiled))
    (org-compile-prefix-format 'todo)
    (dolist (item (dumb-agenda-rg-todos directory keywords))
      (pcase-let ((`(,file ,line ,keyword ,heading) item))
        (let* ((state (propertize (format org-agenda-todo-keyword-format keyword)
                                  'face (org-get-todo-face keyword)))
               (text (concat state " " heading))
               (category (file-name-base file))
               (formatted (org-agenda-format-item "" text nil category))
               (start (point)))
          (insert formatted)
          (add-text-properties start (point)
                               (list 'dumb-file file 'dumb-line line
                                     'org-category category 'todo-state keyword
                                     'format org-prefix-format-compiled))
          (make-button start (point) 'file file 'line line 'follow-link t
                       'face nil 'mouse-face 'highlight
                       'action #'dumb-agenda-open-rg-todo)
          (insert "\n"))))))

(defun dumb-agenda ()
  "launch dumb-agenda"
  (interactive)
  (let ((search-directory howm-directory)
      (todo-keywords (with-temp-buffer
                       (org-mode)
                       (copy-sequence org-todo-keywords-1)))
      ;; (org-agenda-files (list buffer-file-name))
      (org-agenda-finalize-hook
       (cons (lambda ()
               (end-of-buffer)
               (newline)
               (dumb-agenda-insert-rg-todos search-directory todo-keywords)
               (use-local-map (copy-keymap (current-local-map)))
               (local-set-key (kbd "C-c C-t") #'dumb-agenda-todo)
               (local-set-key (kbd "t") #'dumb-agenda-todo))
             
             org-agenda-finalize-hook)))
    
  (org-agenda nil))
  )

