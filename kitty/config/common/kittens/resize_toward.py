"""Move the active window's split border in a fixed direction.

Kitty's built-in `resize_window wider/narrower` acts on the active window,
so the border moves left or right depending on which side of the split the
active window is on. This kitten moves the border in the direction given,
regardless of which window is active.

Usage in kitty.conf:
    map alt+shift+h kitten ~/dotfiles/kitty/config/common/kittens/resize_toward.py left 2
"""

from kittens.tui.handler import result_handler


def main(args: list[str]) -> str:
    pass


@result_handler(no_ui=True)
def handle_result(args: list[str], answer: str, target_window_id: int, boss) -> None:
    direction = args[1]
    increment = int(args[2]) if len(args) > 2 else 1

    tab = boss.active_tab
    if tab is None:
        return

    # A neighbor on the side we're moving toward means that border is the
    # active window's own edge, so the window grows. Otherwise, the border on
    # the opposite side moves toward us, so the window shrinks.
    edge, opposite, axis = {
        'left': ('left', 'right', 'horizontal'),
        'right': ('right', 'left', 'horizontal'),
        'up': ('top', 'bottom', 'vertical'),
        'down': ('bottom', 'top', 'vertical'),
    }[direction]

    if tab.neighboring_group_id(edge) is not None:
        grow = True
    elif tab.neighboring_group_id(opposite) is not None:
        grow = False
    else:
        return

    if axis == 'horizontal':
        quality = 'wider' if grow else 'narrower'
    else:
        quality = 'taller' if grow else 'shorter'
    tab.resize_window(quality, increment)
