@echo off
set AIQA_RUNTIME_ENGINE=host
set AIQA_DOCKER_RUNTIME=none
set AIQA_RUNTIME_MODE=vm_control_plane
python RUN_GUI_FIRST.py --host 0.0.0.0 --port 8080
