;;; asdasd-shell-wsl.el --- Run asynchronous shell commands in WSL -*- lexical-binding: t; -*-

(require 'subr-x)
(require 'comint)
(require 'asdasd-ux-advice)

(defconst asdasd-shell-wsl--sudo-prompt "EMACS_WSL_SUDO_PASSWORD:")

(defun asdasd-shell-wsl--command (command)
  "Add sudo options to COMMAND when it starts with `sudo'."
  (if (and (string-match "\\`[[:space:]]*sudo\\_>" command)
           (or (= (match-end 0) (length command))
               (memq (aref command (match-end 0)) '(?\s ?\t ?\n))))
      (concat (substring command 0 (match-end 0))
              " -S -p " asdasd-shell-wsl--sudo-prompt
              (substring command (match-end 0)))
    command))

(defun asdasd-shell-wsl--ask-sudo-password (process)
  "Ask for a sudo password and send it to PROCESS without echoing it."
  (when (process-live-p process)
    (condition-case nil
        (let ((password (read-passwd "WSL sudo password: ")))
          (when (process-live-p process)
            (process-send-string process (concat password "\n"))))
      (quit (delete-process process)))))

(defun asdasd-shell-wsl--output-filter (process text)
  "Insert TEXT from PROCESS and respond to sudo password prompts."
  (let ((buffer (process-buffer process))
        (main-process (or (process-get process 'asdasd-shell-wsl-main-process)
                          process)))
    (when (buffer-live-p buffer)
      (with-current-buffer buffer
        (if (derived-mode-p 'comint-mode)
            (comint-output-filter process text)
          (let ((inhibit-read-only t))
            (save-excursion
              (goto-char (process-mark process))
              (insert text)
              (set-marker (process-mark process) (point)))))
        (let ((inhibit-read-only t))
          (save-excursion
            (goto-char (point-min))
            (while (search-forward asdasd-shell-wsl--sudo-prompt nil t)
              (replace-match "[sudo password requested]\n" t t)
              (run-at-time 0 nil #'asdasd-shell-wsl--ask-sudo-password
                           main-process))))))))

(defun asdasd-shell-wsl-async-shell-command (command &optional output-buffer error-buffer)
  "Run COMMAND asynchronously with Bash in WSL.
Use the current `default-directory' as the WSL working directory.
OUTPUT-BUFFER and ERROR-BUFFER are buffer names or buffers, as with
`async-shell-command'.  When ERROR-BUFFER is nil, merge stderr into
OUTPUT-BUFFER.  A command beginning with `sudo' prompts for its
password in the Emacs minibuffer.  The output buffer uses Comint, so
you can send input to long-running commands with RET.  Return the process."
  (interactive (list (read-shell-command "WSL shell command: ")))
  (let* ((wsl (or (executable-find "wsl.exe")
                  (user-error "wsl.exe was not found in PATH")))
         (directory (expand-file-name default-directory))
         (output (if output-buffer
                     (get-buffer-create output-buffer)
                   (generate-new-buffer "*WSL Async Shell Command*")))
         (error-output (when error-buffer
                         (let ((buffer (get-buffer-create error-buffer)))
                           (unless (eq buffer output) buffer)))))
    (when (get-buffer-process output)
      (user-error "A process is already running in %s" (buffer-name output)))
    (when (and error-output (get-buffer-process error-output))
      (user-error "A process is already running in %s" (buffer-name error-output)))
    (with-current-buffer output
      (let ((inhibit-read-only t))
        (erase-buffer)
        (comint-mode)
        (insert "$ " command "\n\n")))
    (when error-output
      (with-current-buffer error-output
        (let ((inhibit-read-only t)) (erase-buffer))
        (special-mode)))
    (let ((process
           (make-process
            :name "wsl-shell-command"
            :buffer output
            :stderr error-output
            :command (list wsl "--cd" directory "--exec" "bash" "-lc"
                           (asdasd-shell-wsl--command command))
            :connection-type 'pipe
            :noquery t
            :filter #'asdasd-shell-wsl--output-filter
            :sentinel (lambda (process event)
                        (when (memq (process-status process) '(exit signal))
                          (let ((buffer (process-buffer process)))
                            (when (buffer-live-p buffer)
                              (with-current-buffer buffer
                                (let ((inhibit-read-only t))
                                  (goto-char (point-max))
                                  (insert "\nWSL command " (string-trim event)))))))))))
      (with-current-buffer output
        (set-marker (process-mark process) (point-max)))
      (when error-output
        (when-let ((stderr-process (get-buffer-process error-output)))
          (process-put stderr-process 'asdasd-shell-wsl-main-process process)
          (set-process-filter stderr-process #'asdasd-shell-wsl--output-filter)
          (with-current-buffer error-output
            (set-marker (process-mark stderr-process) (point-max)))))
      (display-buffer output)
      process)))

(advice-add 'asdasd-shell-wsl-async-shell-command :filter-args #'asdasd-async-shell-command-advice)

(provide 'asdasd-shell-wsl)
;;; asdasd-shell-wsl.el ends here
