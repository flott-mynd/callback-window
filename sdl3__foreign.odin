package sdl3

when ODIN_OS == .Windows {
	@(extra_linker_flags="/NODEFAULTLIB:" + ("libcmt"))
	@(export) foreign import lib { 
	"SDL3-static.lib",
	"system:Winmm.lib",
	"system:Gdi32.lib",
	"system:User32.lib",
	"system:Shell32.lib",
	"system:Advapi32.lib",
	"system:advapi32.lib",
	"system:ole32.lib",
	"system:oleaut32.lib",
	"system:setupapi.lib",
	"system:version.lib",
	"system:imm32.lib",
	"system:cfgmgr32.lib",
 }
} else {
	@(export) foreign import lib { "system:SDL3" }
}