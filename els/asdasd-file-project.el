(defun asdasd-file-project-find-symbol ()
  ""
  (interactive)
  (let ((symbol (thing-at-point 'symbol t)))
    (if current-prefix-arg
        (call-interactively 'project-find-regexp)
      (project-find-regexp symbol))
    (with-current-buffer "*xref*" (rename-buffer (format "%s%s*" (buffer-name) symbol)))
    ))


(use-package project
  :bind ("C-x p g" . asdasd-file-project-find-symbol))

(use-package projectile
  :config )

(use-package todo-projectile
  :straight (:host github :repo "WolfeCub/todo-projectile"))

