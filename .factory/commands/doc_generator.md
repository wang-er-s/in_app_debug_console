主代理看到这条 command 后，应当立即调用 `doc-generator` subagent。
调用 subagent 时，只把这句原样作为任务提示词传入：
"根据当前的git diff补全文档"
不要由主代理自行补充 prompt、背景、约束或范围说明。
其他需要提示的东西都在 subagent 里边。
