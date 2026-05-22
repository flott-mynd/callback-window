package main_callback_template

import "base:runtime"
import "core:c"
import "core:math"
import "core:time"
import sdl "vendor:sdl3"

default_context: runtime.Context

window: ^sdl.Window
gpu: ^sdl.GPUDevice
start_time:time.Tick

main :: proc(){
	quit := proc "c" (appstate: rawptr, r: sdl.AppResult) {}
	sdl.EnterAppMainCallbacks(0,nil,init,loop,event,quit)
}

init :: proc "c" (appstate:^rawptr,argc: c.int, argv: [^]cstring)-> sdl.AppResult{
	context = default_context
	if !sdl.Init(sdl.INIT_VIDEO) {
		sdl.Log("fail")
		return sdl.AppResult.FAILURE;
	}
	window = sdl.CreateWindow("window", 400, 400, {.RESIZABLE});assert(window!=nil)
	gpu = sdl.CreateGPUDevice({.SPIRV},true,nil);assert(gpu!=nil)
	ok:= sdl.ClaimWindowForGPUDevice(gpu,window)
	sdl.SetWindowSurfaceVSync(window,1)
	start_time = time.tick_now()
	return sdl.AppResult.CONTINUE
}
loop :: proc "c" (appstate: rawptr)->sdl.AppResult{
	context = default_context
	t := time.duration_seconds(time.tick_since(start_time))
		cmd_buf := sdl.AcquireGPUCommandBuffer(gpu)
		swapchain: ^sdl.GPUTexture
		ok := sdl.WaitAndAcquireGPUSwapchainTexture(cmd_buf, window, &swapchain, nil, nil); assert(ok)
		if swapchain != nil{
			color_target := sdl.GPUColorTargetInfo {
				texture = swapchain,
				load_op = .CLEAR,
				clear_color = { f32(math.sin(t*4.1)+1)/2, f32(math.sin(t*4.25)+1)/2, f32(math.sin(t*4.5)+1)/2, 1},
				store_op = .STORE
			}
			render_pass := sdl.BeginGPURenderPass(cmd_buf, &color_target, 1, nil)
			sdl.EndGPURenderPass(render_pass)
		}
		ok = sdl.SubmitGPUCommandBuffer(cmd_buf); assert(ok)
	
	return sdl.AppResult.CONTINUE
}
event :: proc "c"(appresult: rawptr, event: ^sdl.Event)-> sdl.AppResult{
	context = default_context
		if event.type == sdl.EventType.QUIT {
		return sdl.AppResult.SUCCESS
	}
	if event.key.scancode == .ESCAPE{
		return sdl.AppResult.SUCCESS
	}
	return sdl.AppResult.CONTINUE
}