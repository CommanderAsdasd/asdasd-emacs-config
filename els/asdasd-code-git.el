(use-package vc
  )

(defun asdasd-code-git-clone-url (url)
  ""
  (interactive  "MUrl: ")
  (vc-clone url))


(use-package magit
  :straight t
  :config (shell-command "git config --global core.editor emacsclient")
  (shell-command "git config status.showUntrackedFiles all"))



(use-package git-gutter
  :config )

(defun asdasd-code-git-wsl-push ()
  (interactive)
  (async-shell-command (format "wsl -e bash -c \"cd /mnt/%s ; git push\"" (string-replace ":" "" default-directory)) "*wsl-push*" "*wsl-push*"))

(defun asdasd-code-git-wsl-fetch ()
  (interactive)
  (async-shell-command (format "wsl -e bash -c \"cd /mnt/%s ; git fetch\"" (string-replace ":" "" default-directory)) "*wsl-fetch*" "*wsl-fetch*"))

(provide 'asdasd-code-git)