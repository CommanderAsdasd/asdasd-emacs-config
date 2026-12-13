(use-package register
  :straight (:type built-in)
  :bind* ("C-` i" . insert-register)
  ("C-` j" . jump-to-register)
  ("C-` w" . copy-to-register)
  ("C-` c" . consult-register))


