;;; Quantity By Layer 1.0.0 - command: QTYBYLAYER
(vl-load-com)

(defun qbl:num (x) (rtos x 2 2))

(defun qbl:measure (e / end len area)
  (setq end (vl-catch-all-apply 'vlax-curve-getEndParam (list e)))
  (if (not (vl-catch-all-error-p end))
    (progn
      (setq len (vl-catch-all-apply 'vlax-curve-getDistAtParam (list e end)))
      (if (not (vl-catch-all-error-p len))
        (progn
          (setq area 0.0)
          (if (vlax-curve-isClosed e)
            (progn
              (setq area (vl-catch-all-apply 'vlax-curve-getArea (list e)))
              (if (vl-catch-all-error-p area) (setq area 0.0))))
          (list len area))))))

(defun qbl:collect (ss / i e m layer old data)
  (setq i 0)
  (repeat (sslength ss)
    (setq e (ssname ss i) i (1+ i))
    (if (setq m (qbl:measure e))
      (progn
        (setq layer (cdr (assoc 8 (entget e)))
              old (assoc layer data))
        (if old
          (setq data (subst (list layer (1+ (cadr old))
                                  (+ (caddr old) (car m))
                                  (+ (cadddr old) (cadr m)))
                            old data))
          (setq data (cons (list layer 1 (car m) (cadr m)) data))))))
  (vl-sort data
    (function (lambda (a b) (< (strcase (car a)) (strcase (car b)))))))

(defun qbl:text (pt h str)
  (entmake (list '(0 . "TEXT") (cons 10 pt) (cons 40 h) (cons 1 str))))

(defun qbl:table (rows pt h / x y w0 widths i)
  (setq w0 8)
  (foreach r rows (setq w0 (max w0 (strlen (car r)))))
  (setq widths (list (* h (+ w0 3)) (* h 8) (* h 16) (* h 16))
        y (cadr pt))
  (foreach r rows
    (setq x (car pt) i 0)
    (foreach cell r
      (qbl:text (list x y (caddr pt)) h cell)
      (setq x (+ x (nth i widths)) i (1+ i)))
    (setq y (- y (* h 1.8)))))

(defun qbl:csv (rows path / f)
  (if (setq f (open path "w"))
    (progn
      (foreach r rows
        (write-line
          (strcat "\"" (car r) "\"," (cadr r) "," (caddr r) "," (cadddr r))
          f))
      (close f)
      (princ (strcat "\nSaved: " path)))
    (princ "\nCould not write the file. Is it open in Excel?")))

(defun c:QTYBYLAYER (/ ss data rows h pt path)
  (princ "\nSelect lines, polylines, arcs, circles, ellipses or splines: ")
  (setq ss (ssget '((0 . "LINE,LWPOLYLINE,POLYLINE,ARC,CIRCLE,ELLIPSE,SPLINE"))))
  (if (and ss (setq data (qbl:collect ss)))
    (progn
      (setq rows (cons '("Layer" "Count" "Length" "Area")
                       (mapcar
                         (function (lambda (d)
                           (list (car d) (itoa (cadr d))
                                 (qbl:num (caddr d)) (qbl:num (cadddr d)))))
                         data)))
      (foreach r rows
        (princ (strcat "\n" (car r) " | " (cadr r) " | "
                       (caddr r) " | " (cadddr r))))
      (if (setq pt (getpoint "\nPick table position <skip>: "))
        (progn
          (setq h (getdist (strcat "\nText height <" (rtos (getvar "TEXTSIZE")) ">: ")))
          (if (not h) (setq h (getvar "TEXTSIZE")))
          (qbl:table rows (trans pt 1 0) h)))
      (initget "Yes No")
      (if (= (getkword "\nExport to CSV? [Yes/No] <No>: ") "Yes")
        (if (setq path (getfiled "Save CSV" (getvar "DWGPREFIX") "csv" 1))
          (qbl:csv rows path))))
    (princ "\nNothing to measure."))
  (princ))

(princ "\nQuantity By Layer loaded. Type QTYBYLAYER.")
(princ)
