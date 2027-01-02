cmake_minimum_required(VERSION 3.22.1)
project("ecosistema_dsp")

add_library(
    ecosistema_dsp
    SHARED
    audio_dsp_engine.cpp
)

find_library(log-lib log)
target_link_libraries(ecosistema_dsp ${log-lib})
