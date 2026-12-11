[global]
    monitor = 0
    follow = mouse
    width = (300, 400)
    height = 300
    origin = top-right
    offset = 12x40
    progress_bar = true
    progress_bar_height = 6
    progress_bar_frame_width = 0
    progress_bar_corner_radius = 0
    icon_corner_radius = 0
    corner_radius = 0
    separator_height = 2
    padding = 12
    horizontal_padding = 14
    frame_width = 2
    frame_color = "@FRAME@"
    gap_size = 6
    separator_color = frame
    font = Inter 10
    line_height = 0
    markup = full
    format = "<b>%s</b>\n%b"
    alignment = left
    show_age_threshold = 60
    ellipsize = middle
    ignore_newline = false
    stack_duplicates = true
    hide_duplicate_count = false
    show_indicators = yes
    icon_position = left
    min_icon_size = 32
    max_icon_size = 64
    sticky_history = yes
    history_length = 50
    dmenu = /usr/bin/rofi -dmenu -p dunst:
    browser = xdg-open
    always_run_script = false
    title = Dunst
    class = Dunst
    notification_limit = 6
    mouse_left_click = close_current
    mouse_middle_click = do_action, close_current
    mouse_right_click = close_all

[urgency_low]
    background = "@BG@"
    foreground = "@FG@"
    timeout = 5

[urgency_normal]
    background = "@BG@"
    foreground = "@FG@"
    timeout = 10

[urgency_critical]
    background = "@BG@"
    foreground = "@FG@"
    frame_color = "@FG@"
    timeout = 0
