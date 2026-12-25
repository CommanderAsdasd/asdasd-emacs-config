(require 'asdasd-os-win)

(use-package nameframe)

(when (asdasd-os-win-wsl-p)
  (setq frame-title-format '(multiple-frames "%b" ("" "%b - WSL GNU Emacs at " system-name))))

(setq frame-title-format '(multiple-frames "%b" ("" "%b - GNU Emacs at " system-name)))

(provide 'asdasd-ui-frame)