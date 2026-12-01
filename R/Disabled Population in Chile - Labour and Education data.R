#Disabled Population in Chile: Labour and Education Data
#Author: Andrea Martínez Rojas
#November 2026
setwd("C:/Users/afmar/OneDrive/Desktop/Disability Research Project/R")
library(tidyverse)
library(haven)
library(readxl)
library(skimr)
library(renv)
library(here)
library(quarto)
library(survey)
library(srvyr)
library(gt)
library(arrow)
library(duckdb)
library(DBI)
library(labelled)

#Section 1: CASEN
##CASEN 2015
load("C:/Users/afmar/OneDrive/Desktop/Disability Research Project/data/raw/CASEN/CASEN 2015/casen_2015.RData")

nrow(base_casen_2015)
#[1] 266.968

names(base_casen_2015)
ncol(base_casen_2015)
#[1] 809
#We keep relevant variables.
subset_casen_2015 <- select(base_casen_2015, id_vivienda, folio, o, region, region_geo, area, hogar, tot_per_h,tot_par,tot_nuc, expr, expr_div, 
                            varstrat, varunit,pco1, sexo, edad, ecivil, nucleo, e1, e2a, e2b, e3, e4,e5a,
                            e5b, e6a, e6c_cod, e6d, e7depen, e7te, e7sup_gratuidad, e8, e10e, e11a,e11bt1, e11bt2, e16t1, e16t2, o1, o2, o3, o4, 
                            o5, o6, o7r1, o7r2, oficio1_88, o10, o11, o12, o15, o16, o17, o18, o19, o20, rama1_rev3, o25a_hr, 
                            o25a_min, o25c, o26, o27, o28, o29, o30, ch1, y1, y2d, y20d, y20e, y27a, y27b, y27c,
                            y27e, s31c1, s31c2, s31c3, s32a, s32b, s32c, s32d, s32e, s32f, s32g, s33a, s33b, s33c, s33d, s33e, s33f, s34_1a,
                            s34_2a, s34_1b, s34_2b, s34_1c, s34_2c, s34_1d, s34_2d, s34_1e, s34_2e, s34_1f, s34_2f, s34_1g, s34_2g, s34_1h,
                            s34_2h, s34_1i, s34_2i, s34_1j, s34_2j, ch4, r1a, r3, r8q, r10a, r10b, r21, r22, yinv01, yinv02, yinv03, y2604, y2004,
                            y2005, yaut, ysub, ytot, yautcor, ytotcor, yautcorh, ymonecorh, pobreza, pobreza_2013, yoprcor, ytrabajocor, ypchautcor,
                            ypchtotcor, dau, dautr, qaut, qautr, pobreza_multi_2015, pobreza_multi_4d, hh_d_asis_2015, hh_d_rez_2015, hh_d_esc_2015,
                            hh_d_prevs_2015, hh_d_acc_2015, analfabetismo, agnoesc, esc, desercion, rezagobasica, rezagomedia, asiste, educc, depen,
                            activ, asalariado, contrato, cotiza, pueblos_indigenas, tipohogar, tot_hog, ind_hacina, ind_san )
                            
#Label variables according to the codebook to make the database easier to navigate                           
var_label(subset_casen_2015$e1) <- "Sabe leer y escribir"
var_label(subset_casen_2015$e2a) <- "¿Se encuentra participando en nivelación de enseñanza básica o media?"
var_label(subset_casen_2015$e2b) <- "¿Asiste a Nivelación de Estudios Básicos o Medios?"
var_label(subset_casen_2015$e3) <- "Actualmente, ¿asiste a algún establecimiento educacional?"
var_label(subset_casen_2015$e4) <- "¿Cuál es la principal razón para no asistir estab. educacional? (0 a 6 años)"
var_label(subset_casen_2015$e5a) <- "¿Principal razón para no asistir estab. educacional? (7 a 30 años)"
var_label(subset_casen_2015$e6a) <- "¿Cuál es el nivel más alto alcanzado o el nivel educacional actual?"
var_label(subset_casen_2015$e6c_cod) <- "¿Cuál es el nombre de la carrera o programa de estudios? (cod)"
var_label(subset_casen_2015$e6d) <- "¿En qué tipo de institución realizó su educación superior?"
var_label(subset_casen_2015$e7depen) <- "depen. Dependencia del establecimiento (Mineduc)"
var_label(subset_casen_2015$e7te) <- "te. Tipo de enseñanza" 
var_label(subset_casen_2015$e7sup_gratuidad) <- "e7sup_gratuidad. Gratuidad"
var_label(subset_casen_2015$e8) <- "¿Cuál es la dependencia administrativa del establecimiento?"
var_label(subset_casen_2015$e10e) <- "En el año escolar 2015, ¿ha recibido tarjeta JUNAEB para alimentación?"
var_label(subset_casen_2015$e11a) <- "En el año escolar 2015, ¿ha recibido o recibió alguna beca?"
var_label(subset_casen_2015$e11bt1) <- "¿Ha recibido o recibió algunas de estas becas? Beca 1"
var_label(subset_casen_2015$e11bt2) <- "¿Ha recibido o recibió algunas de estas becas? Beca 2"
var_label(subset_casen_2015$e16t1) <- "En el año escolar 2015, ¿recibe créditos universitarios...? Tipo 1"
var_label(subset_casen_2015$e16t2) <- "En el año escolar 2015, ¿recibe créditos universitarios...? Tipo 2"
var_label(subset_casen_2015$o1) <- "La semana pasada, ¿trabajó al menos 1 hora, sin considerar quehaceres hogar?"
var_label(subset_casen_2015$o2) <- "Aunque no trabajó, ¿realizó alguna actividad por al menos 1 hora?"
var_label(subset_casen_2015$o3) <- "Aunque no trabajó, ¿tenía algún empleo del que estuvo ausente temporalmente?"
var_label(subset_casen_2015$o4) <- "¿Ha trabajado alguna vez?"
var_label(subset_casen_2015$o5) <- "Si le ofrecieran un trabajo, ¿estaría disponible para comenzar a trabajar?"
var_label(subset_casen_2015$o6) <- "¿Buscó trabajo remunerado en las últimas 4 semanas?"
var_label(subset_casen_2015$o7r1) <- "¿Cuál es la razón o razones...? Razón 1"
var_label(subset_casen_2015$o7r2) <- "¿Cuál es la razón o razones...? Razón 2"
var_label(subset_casen_2015$oficio1_88) <- "Oficio (1 dígitos) CIUO 88"
var_label(subset_casen_2015$o10) <- "¿Cuántas horas trabaja habitualmente por semana en su trabajo principal?"
var_label(subset_casen_2015$o11) <- "¿Ud. está dispuesto a trabajar más horas a la semana?"
var_label(subset_casen_2015$o12) <- "¿Su trabajo o negocio principal es de tipo…?"
var_label(subset_casen_2015$o15) <- "En su trabajo o negocio principal, ¿usted trabaja como?"
var_label(subset_casen_2015$o16) <- "En su trabajo principal, ¿qué tipo de contrato o acuerdo de trabajo tiene…?"
var_label(subset_casen_2015$o17) <- "En su trabajo principal, ¿tiene contrato de trabajo escrito?"
var_label(subset_casen_2015$o18) <- "En su trabajo principal, ¿qué tipo de contrato o acuerdo de trabajo tiene?"
var_label(subset_casen_2015$o19) <- "¿Qué tipo de horario tiene en su trabajo actual?"
var_label(subset_casen_2015$o20) <- "¿Con quién firmó su contrato o estableció su acuerdo de trabajo?"
var_label(subset_casen_2015$rama4_rev3) <- "Rama (1 dígito) CIIU Rev. 3"
var_label(subset_casen_2015$o25a_hr) <- "En un día habitual, ¿cuánto tiempo en total tarda...? Horas"
var_label(subset_casen_2015$o25a_min) <- ""
var_label(subset_casen_2015$o25c) <- ""
var_label(subset_casen_2015$o26) <- ""
var_label(subset_casen_2015$o27) <- ""
var_label(subset_casen_2015$o28) <- ""
var_label(subset_casen_2015$o29) <- ""
var_label(subset_casen_2015$o30) <- ""
var_label(subset_casen_2015$ch1) <- ""
var_label(subset_casen_2015$y1) <- ""
var_label(subset_casen_2015$y2d, y20d, y20e, y27a, y27b, y27c) <- ""

#Create new variables 

disabled <-
  
beneficios_educ <-

beca <-
  



table(subset_casen_2015$educc) 
subset_casen_2015%>% count(educc) %>% mutate(porc = n / sum(n) * 100)

