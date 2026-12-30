#!/usr/bin/perl
$pdf_mode = 1;          # Generate PDF directly
$pdflatex = 'pdflatex -interaction=nonstopmode -synctex=1 %O %S';
$pdf_previewer = 'zathura %O %S';   # Use zathura (you already have it installed)
$preview_continuous_mode = 1;
