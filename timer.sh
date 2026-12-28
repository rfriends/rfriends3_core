timer_start()
{
    _timer_start=$(date +%s)
    _timer_start_text=$(date '+%H:%M:%S')
}

timer_end()
{
    _timer_end=$(date +%s)
    _timer_end_text=$(date '+%H:%M:%S')

    _timer_elapsed=$((_timer_end - _timer_start))

    printf '=================\n'
    printf 'start  : %s\n' "$_timer_start_text"
    printf 'end    : %s\n' "$_timer_end_text"
    printf 'elapse : %02d:%02d:%02d\n' \
        $((_timer_elapsed / 3600)) \
        $((_timer_elapsed % 3600 / 60)) \
        $((_timer_elapsed % 60))
    printf '=================\n'
}
