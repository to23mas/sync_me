pub const PutCodes = struct {
    pub const PutChar = "\x1b[{};{}H{c}";
};

pub const ClearCodes = struct {
    pub const ClearScreen = "\x1b[2J";
    pub const ClearLine = "\x1b[2K";
};

pub const CursorCodes = struct {
    pub const Hide = "\x1b[?25l";
    pub const Show = "\x1b[?25h";
};

pub const ColorCodes = struct {
    pub const SetBg = "\x1b[48;5;{}m";
    pub const ResetBg = "\x1b[49m";
};
