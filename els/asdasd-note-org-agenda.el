(require 'asdasd-note-org-node)

(use-package org
  :straight nil
  :custom (org-agenda-sorting-strategy '((agenda time-down habit-down urgency-down category-keep)
                                         (todo time-up priority-down category-keep) (tags urgency-down category-keep)
                                         (search category-keep)))
  :bind ("C-c o a" . org-agenda)
  ;; (org-agenda-files
  ;;          (last (sort (org-node-list-files)
  ;;               ((lambda (item) (parse-time-string (apply 'concat (subseq (split-string (file-name-base (car (last (file-name-split item)))) "-") 0 3)))))
  ;;                      ) 10))
  )


(use-package org-agenda-files-track
  :PROPERTIES:
:ID:       42cea1b1-856f-4ae8-b18d-2daa53b5c1a3
:END:
#+title:      [2026-05-05 16:21]+ RAG usage - Optimizing Foundation Models course
#+date:       [2026-05-05 Tue 16:20]
#+filetags:   :learning:project:
#+identifier: 20260505T162003
#+signature:  4b1


* [2026-05-05 16:20] finish course
:PROPERTIES:
:ID:       7a0a5e43-c461-4191-9d85-87889b4d5bb8
:END:
https://learn.epam.com/catalog/detailsPage?id=2f8b7b9a-4581-460f-9e48-0d045213ef75  

* [2026-05-07 19:12:23] Overview
:PROPERTIES:
:ID:       fc0f89e2-9319-4045-88f9-24719ac62feb
:END:
** Description
*** In this course, you will explore two techniques to improve the performance of a foundation model (FM): 
****  Retrieval Augmented Generation (RAG)
****  and fine-tuning. 
*** You will learn about
****  Amazon Web Services (AWS)
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 19:19]
:END:
*****  services that help store embeddings with vector databases,
****  the role of agents in multi-step tasks,
****  define methods for fine-tuning an FM,
****  how to prepare data for fine-tuning,
****  and more.
***  Course level: Fundamental. Duration: 1 hour. This course includes interactive elements, text instruction, and illustrative graphics.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 19:12]
:END:
  
* Business case
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 19:24]
:END:
https://html.cdn.contentraven.com/crcloud/uploads/aws_partners_11276/encryptedfile/629442/v2.0/scormdriver/indexAPI.html?endpoint=https://lrs.example.com/xapi/&auth=Basic%20xxxxx&actor=%7B%22name%22%3A%22+%22%2C%22mbox%22%3A%22aleksandr_tankovskii%40epam.com%22%7D
** Introduction: AnyCompany, a telecom company
*** AnyCompany is a telecommunications provider offering phone and internet services. 
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:23]
:END:
*** Typically, customers experiencing issues contact AnyCompany's support center by phone, 
****  a process that is both costly and inefficient.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:23]
:END:
*** To streamline support, AnyCompany is shifting toward online solutions, 
****  initially creating an FAQ section on their website to address common problems.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:40]
:END:
****  Despite this, the volume of online support tickets remains high.
****  To further reduce the workload on their staff and enhance customer service efficiency, AnyCompany is exploring the potential of generative artificial intelligence (AI) to develop a chatbot. The chatbot would be capable of guiding customers, answering common issues, and performing certain tasks autonomously such as ordering a new phone, upgrading the phone plan to get more 5G data, and so on.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:23]
:END:
*** AnyCompany has a target of decreasing the number of online tickets by 70 percent  after putting the chatbot into production.  
**** The company will also monitor the customer satisfaction score by providing a survey to their customers after solving their issues. 
**** With the addition of the chatbot, the company wishes to reach a satisfaction score of at least 4 out of 5.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:24]
:END:
*** Architecture diagram of the AnyCompany support system.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:24]
:END:
** Look further into the solution
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:23]
:END:
*** To build the chatbot, AnyCompany needs to choose a foundation model (FM).
****  The model will need capabilities in natural language processing (NLP) and understanding, 
**** in addition to an integration with AnyCompany's backend system for automation.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:24]
:END:
*** AnyCompany needs to choose a large language model (LLM) 
****  because these FMs have the ability to understand and process natural language.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:38]
:END:
*** LLMs are trained over a large amount of public data, 
****  which is great for general language understanding. 
**** However, this is not optimal to answer specific customer requests about AnyCompany's services.
****  Therefore, AnyCompany needs a way to incorporate  
***** data
*****  and a knowledge base
******  coming from AnyCompany 
***** to improve the accuracy of the chatbot's answers 
******  by providing it with more context.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:24]
:END:
*** This additional data might come from chat logs, previously handled support tickets, or even support call recordings.  
**** The data needs to be
***** collected
***** anonymized
***** and cleansed
***  to be incorporated in a knowledge base 
****  that can, in turn, be used by the chatbot.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:36]
:END:
*** Finally, because AnyCompany is willing to have the chatbot handle some tasks autonomously,  
**** the chatbot needs to be able to launch additional functions 
*****  that can modify parameters in customers' accounts.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:36]
:END:
** In the next lesson, you will learn about how RAG can help AnyCompany.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:23]
:END:

* [2026-05-07 20:41:56] Retrieval-Augmented Generation
https://html.cdn.contentraven.com/crcloud/uploads/aws_partners_11276/encryptedfile/629442/v2.0/scormdriver/indexAPI.html?endpoint=https://lrs.example.com/xapi/&auth=Basic%20xxxxx&actor=%7B%22name%22%3A%22+%22%2C%22mbox%22%3A%22aleksandr_tankovskii%40epam.com%22%7D
** Introduction
*** In the previous lesson, the business case of AnyCompany illustrated how FMs are not enough to provide qualified outputs on their own.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:43]
:END:
***  In this lesson, you will learn the Retrieval-Augmented Generation (RAG) approach 
****  that allows FMs to query knowledge bases 
*****  to provide accurate and up-to-date answers to customer prompts.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:43]
:END:
** From dataset to vector embeddings
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:42]
:END:
*** Enterprise datasets
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:42]
:END:
**** Although LLMs can generate
***** human-like text
***** image
***** audio
***** and more from prompts
 
****  this capability might not meet the specific needs of enterprises.
:PROPERTIES:
:CREATED:  [2026-05-07 Thu 20:44]
:END:
**** Customized enterprise applications require these models to process relevan :init (defun my/org-agenda-files-track-init ()
          "(Re)initialize dynamic agenda files.

This can take a long time, so it is recommended to run this only
on installation and when first tasks are added to many files via
methods the save hook cannot detect, like file synchronization."
          (interactive)
          ;; ;; uncomment if storing org-agenda-files in file
          ;; (make-empty-file org-agenda-files 'force)
          (org-store-new-agenda-file-list
           (append (list "c:/Users/AleksandrTankovskii(/git/News_scraping_assignment/") (directory-files-recursively
            org-directory (rx ".org" eos)
            nil
            ;; ignore hidden directories like .git and .attach
            (lambda (subdir)
              (not (eq ?. (string-to-char (file-name-nondirectory subdir))))))))
          ;; use ql here if desired
          (org-agenda-files-track-cleanup-files 'full)
          (message "Initialized agenda files"))
  :config
  ;; (my/org-agenda-files-track-init)
  (org-agenda-files-track-mode))


(use-package nano-agenda)
