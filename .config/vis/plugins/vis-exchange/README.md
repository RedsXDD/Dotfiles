Operators for swapping two ranges of text[1].

## Usage

- NORMAL mode:

    `cx` _`textobject`_`|`_`motion`_ - On first use, marks the range. On second use, swaps its range with the previously marked one. If one of the ranges is fully contained in the other, it replaces the containing range.  
    `cxx` - Like `cx`, but uses the current line as range.  
    `cxc` - Clears the range previously marked by a `cx`/`cxx`.

- VISUAL mode:

    `X` - Like `cx`, but uses the visual selection as range.

With multiple cursors, the range at each odd-numbered cursor is swapped with that at the next one, in pairs. Everything happens on the first/only use of the operator.  

[1]: This plugin is an implementation of [tommcdo/vim-exchange](https://github.com/tommcdo/vim-exchange).
