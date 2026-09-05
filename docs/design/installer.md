[install.sh]: ../../scripts/install.sh
[uninstall.sh]: ../../scripts/uninstall.sh
[_AGENTS.md]: ../../global-rules/_AGENTS.md
[_CLAUDE.md]: ../../global-rules/_CLAUDE.md
[skills目录]: ../../skills
[installed.txt]: ../../skills/installed.txt

需创建一些可在Windows Git Bash中运行的脚本。

### [install.sh]

流程：

1. 执行[uninstall.sh]。
2. 在`~/.codex`和`~/.dsh`目录下分别创建名为`AGENTS.md`的符号链接，指向[_AGENTS.md]。
3. 在`~/.claude`目录下创建名为`CLAUDE.md`的符号链接，指向[_CLAUDE.md]。
4. 读取[skills目录]下的所有一级子目录的名称。
5. 将上一步读取到的每个子目录，分别在`~/.agents/skills`和`~/.claude/skills`两个目录下建立符号链接。
6. 将上一步创建成功的目录名的列表，写入[installed.txt]中。

创建上述任何符号链接时，先检查目标目录下是否已存在与要创建的符号链接的名称相同的文件、目录或符号链接，若存在则先删除已存在的。

### [uninstall.sh]

流程：

1. 判断`~/.codex`和`~/.dsh`目录下是否存在名为`AGENTS.md`，且指向[_AGENTS.md]的符号链接，若是则删除该链接。
2. 判断`~/.claude`目录下是否存在名为`CLAUDE.md`，且指向[_CLAUDE.md]的符号链接，若是则删除该链接。
3. 读取[skills目录]下的所有一级子目录的名称，作为列表写入一个变量中。
4. 判断[installed.txt]是否存在，若存在，则将该文件中存储的列表合并到上一步创建的变量中。
5. 根据最终的列表变量的每一个目录名，依次在`~/.agents/skills`和`~/.claude/skills`两个目录下查找并删除同名目录或符号链接。
6. 删除[installed.txt]。
