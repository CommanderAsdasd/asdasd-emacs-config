(
 use-package server
  :init (require 'server)
  (when (and (>= emacs-major-version 23)
             (equal window-system 'w32))
    (defun server-ensure-safe-dir (dir) "Noop" t)) ; Suppress error "directory
                                        ; ~/.emacs.d/server is unsafe"
                                        ; on windows.
  :config
  (unless (server-running-p)
    (server-start)))

(provide 'asdasd-os-server)