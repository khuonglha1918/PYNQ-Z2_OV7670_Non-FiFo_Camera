## OV7670 Non-fifo Camera Display with PYNQ-Z2

- Display OV7670 camera output through HDMI protocol with different color modes


## Features

- Display Camera output through HDMI in 3 different color modes:
	+ Tint color (blue or green dominated depends on hardware)
	+ Grayscale (black & white)
	+ Edge Detection (similar to AI attached Camera to detect objects)
- Display images in 2 different resolution modes:
	+ Window mode (640x480p)
	+ Full-screen mode (1280x720p)
- Calculate & display real-time FPS value via on-screen display (OSD) api
- Display text via on-screen display (OSD) api
- This particular project utilized a pre-made HDMI IP which can be accessed under the project's directory


## Hardware Requirements

- PYNQ-Z2 FPGA board
- OV7670 Non-fifo Camera module (blue color preferred)
- Standard HDMI cable


## Usage

- After setting up hardware, load the codes to the board via Xilinx Vivado software
- Camera will display output under Tint color mode by default
- Press button BTN0 on PYNQ-Z2 board to switch between different color modes:
	+ Tint color (default)
	+ Grayscale
	+ Edge Detection
- Press button BTN1 on PYNQ-Z2 board to toggle between Window/Full-screen resolution


## Video Reel

https://drive.google.com/file/d/19zxJy4-s__MzKxaxS_KtYCquRMYzOLT3/view?usp=drive_link


## Author

Khuong Le