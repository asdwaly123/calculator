################################################################################
# Automatically-generated file. Do not edit!
################################################################################

SHELL = cmd.exe

# Add inputs and outputs from these tool invocations to the build variables 
CFG_SRCS += \
../mss/pcount3D_mss.cfg 

CMD_SRCS += \
../mss/pcount3D_mss_linker.cmd \
../mss/r4f_linker.cmd 

C_SRCS += \
../mss/mss_main.c \
../mss/pcount3D_cli.c \
../mss/tracker_utils.c 

GEN_CMDS += \
./configPkg/linker.cmd 

GEN_FILES += \
./configPkg/linker.cmd \
./configPkg/compiler.opt 

GEN_MISC_DIRS += \
./configPkg 

C_DEPS += \
./mss/mss_main.d \
./mss/pcount3D_cli.d \
./mss/tracker_utils.d 

GEN_OPTS += \
./configPkg/compiler.opt 

OBJS += \
./mss/mss_main.oer4f \
./mss/pcount3D_cli.oer4f \
./mss/tracker_utils.oer4f 

GEN_MISC_DIRS__QUOTED += \
"configPkg" 

OBJS__QUOTED += \
"mss\mss_main.oer4f" \
"mss\pcount3D_cli.oer4f" \
"mss\tracker_utils.oer4f" 

C_DEPS__QUOTED += \
"mss\mss_main.d" \
"mss\pcount3D_cli.d" \
"mss\tracker_utils.d" 

GEN_FILES__QUOTED += \
"configPkg\linker.cmd" \
"configPkg\compiler.opt" 

C_SRCS__QUOTED += \
"../mss/mss_main.c" \
"../mss/pcount3D_cli.c" \
"../mss/tracker_utils.c" 


