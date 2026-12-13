(defun asdasd-time-get-date (&optional days-from time-string)
  "today or DAYS-FROM today"
  (format-time-string (if time-string time-string "%y-%m-%d") (time-subtract (current-time) (days-to-time (if days-from days-from 0)))))

(defun -time (time &rest times)
  "function to substract timestamps like HH:MM:SS
   eg
>> (-time \"00:04:20\" \"00:03:00\")
=> 00:01:20 "
   
  )


(provide 'asdasd-time)
