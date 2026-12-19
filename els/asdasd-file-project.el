(defun asdasd-file-project-find-symbol ()
  ""
  (interactive)
  (let ((symbol (thing-at-point 'symbol t)))
    (if current-prefix-arg
        (call-interactively 'project-find-regexp)
      (project-find-regexp symbol))
    (with-current-buffer "*xref*" (rename-buffer (format "%s%s*" (buffer-name) symbol)))
    ))

(defun asdasd-file-project-mkdir-from-org-title ()
  "Create D:/<Org TITLE>/ using the current buffer's #+title."
  (interactive)
  (let* ((type (completing-read "project type" (list "vcs" "ytp projects" "other projects")))
         (keywords (org-collect-keywords '("TITLE")))
         (title (string-trim (mapconcat #'identity
                                        (cdr (assoc "TITLE" keywords))
                                        " "))))
    (when (string-empty-p title)
      (user-error "No #+title found"))
    ;; Remove characters Windows does not allow in directory names.
    (setq title (replace-regexp-in-string "[/\\\\:*?\"<>|]" "-" title))
    (let (;; (subdir (if (string= type "git") "git" ""))
          (dir (expand-file-name title (concat "d:/" type))))
      (make-directory dir t)
      (goto-char (point-max))
      (insert (format "# Local Variables:
default-directory: %s
# End:" dir))
      (message "Created: %s" dir))))

(use-package project
  :bind ("C-x p g" . asdasd-file-project-find-symbol))

;; (use-package projectile
;;   :config )

;; (use-package todo-projectile
;;   :straight (:host github :repo "WolfeCub/todo-projectile"))

