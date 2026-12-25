(use-package hy-mode)

(use-package ob-hy
  :custom (hy-shell--interpreter-args '("-i"))
  :config (org-babel-do-load-languages 'org-babel-load-languages
   (add-to-list 'org-babel-load-languages '(hy . t))))


(provide 'asdasd-code-hy)