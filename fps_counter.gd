extends Label

func _process(_delta):
    
    var fps = Performance.get_monitor(Performance.TIME_FPS)
    var frame_time_ms = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
    var physics_time_ms = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
    var draw_calls = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
    var memory_usage_mb = Performance.get_monitor(Performance.MEMORY_STATIC) / 1024.0 / 1024.0
    


    text = """FPS: %d
Frame Time: %.2f ms
Physics Time: %.2f ms
Draw Calls: %d
Memory: %.2f MB""" % [
        fps,
        frame_time_ms,
        physics_time_ms,
        draw_calls,
        memory_usage_mb,
    ]