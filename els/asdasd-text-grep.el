(use-package grep-a-lot)

(use-package wgrep
  :config )



(use-package grep-context
  :config )

(defun asdasd-text-grep-copy-content-as-kill (strings)
  "remove filename:, join STRINGS and save on the `kill-ring'.
With a (point)refix argument, prompt for the separator to join the
STRINGS, which defaults to a newline."
  ;; (type-of strings)
  (let ((strings (replace-regexp-in-string ".*:[[:digit:]]+: *" "" (substring-no-properties strings))))
    (kill-new strings)))




(use-package ripgrep
  :bind ("C-c r r" . ripgrep-regexp)
  ("C-c r e" . consult-everything)
  ("C-c r l" . consult-locate)
  ("C-c r c" . consult-ripgrep)
  (:map embark-general-map
        ("W" . asdasd-text-grep-copy-content-as-kill)))


(provide 'asdasd-text-grep)