################################################################################
# Automatically-generated file. Do not edit!
################################################################################

SHELL = cmd.exe

# Add inputs and outputs from these tool invocations to the build variables 
CFG_SRCS += \
../dss/pcount3D_dss.cfg 

CMD_SRCS += \
../dss/c674x_linker.cmd \
../dss/pcount3D_dss_linker.cmd 

C_SRCS += \
../dss/copyTranspose.c \
../dss/dss_main.c \
../dss/objectdetection.c \
../dss/radarProcess.c 

GEN_CMDS += \
./configPkg/linker.cmd 

GEN_FILES += \
./configPkg/linker.cmd \
./configPkg/compiler.opt 

GEN_MISC_DIRS += \
./configPkg 

C_DEPS += \
./dss/copyTranspose.d \
./dss/dss_main.d \
./dss/objectdetection.d \
./dss/radarProcess.d 

GEN_OPTS += \
./configPkg/compiler.opt 

GEN_MISC_FILES += \
./dss/copyTranspose.oe674 \
./dss/dss_main.oe674 \
./dss/objectdetection.oe674 \
./dss/radarProcess.oe674 

GEN_MISC_DIRS__QUOTED += \
"configPkg" 

GEN_MISC_FILES__QUOTED += \
"dss\copyTranspose.oe674" \
"dss\dss_main.oe674" \
"dss\objectdetection.oe674" \
"dss\radarProcess.oe674" 

C_DEPS__QUOTED += \
"dss\copyTranspose.d" \
"dss\dss_main.d" \
"dss\objectdetection.d" \
"dss\radarProcess.d" 

GEN_FILES__QUOTED += \
"configPkg\linker.cmd" \
"configPkg\compiler.opt" 

C_SRCS__QUOTED += \
"../dss/copyTranspose.c" \
"../dss/dss_main.c" \
"../dss/objectdetection.c" \
"../dss/radarProcess.c" 


