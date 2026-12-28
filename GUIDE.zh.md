# MoonReview 操作指南

## 直接体验

下载 [离线分配台](https://github.com/YangMakes/MoonReview/releases/download/v0.4.0/MoonReview.html)，用现代浏览器打开，无需安装工具链。选择“回避冲突”，把 R1 的 capacity 从 1 改为 2，再点击“重新分配并核验”，缺额应降为 0。导出的 JSON 可以用于命令行核验。切换示例会覆盖当前输入。

## 观察均衡效果

选择“四份任务，三位评审”。四份都能分完，每个人最多评两份。分成 2、2、0 或 2、1、1 都符合上限。新版会选择后者，负荷平方和由 8 降至 6。页面的负荷分布会显示两人各评一份、一人评两份。

`balance` 和 `rebalance` 依次优化总评审数量、个人最高负荷和负荷平方和。已完成的评审也计入工作量。这里按份数计算，没有按作品难度加权，也不按个人容量比例分摊。

## 命令行准备

安装 [MoonBit 工具链](https://www.moonbitlang.com/download/)，在项目根目录运行下列命令。示例使用合成编号。命令行参数可能进入系统进程列表或终端历史，请勿使用真实姓名、学号或联系方式。

## 已经评完两份，第三份派给谁？

在 `examples/resume.json` 中，a 和 b 都能评三份。a 已评完 x 和 y。下面先按原有规则补齐任务，再比较均衡续排结果。

```sh
q=$(cat examples/resume.json)
done_rows='[{"reviewer":"a","paper":"x"},{"reviewer":"a","paper":"y"}]'
moon run cmd/main -- complete "$q" "$done_rows"
plan=$(moon run cmd/main -- rebalance "$q" "$done_rows")
echo "$plan"
moon run cmd/main -- audit "$q" "$plan"
```

按示例顺序，普通补排把 z 派给 a，两人分别评 3 份和 0 份。均衡续排把 z 派给 b，工作量变为 2 份和 1 份。两种方案都完成全部任务。核验返回 `[]` 表示没有发现违反规则的分配。

- 续排时只传入确实已经完成的记录。程序会锁定这些记录，按原顺序保留在结果开头。
- 已完成记录若违反当前规则，程序返回出错行号。请先核对名单和回避设置。
- 核验会根据分配明细重新检查配额，不依赖结果中填写的缺额。核验通过不代表负荷已最优。

## 总名额足够，为什么还缺人？

```sh
q=$(cat examples/bottleneck.json)
moon run cmd/main -- diagnose "$q"
echo $?
```

预期返回以下数据及退出码 1。

```json
{"papers":["x","y"],"demand":"2","supply":1,"shortfall":"1","limits":{"a":1,"b":0}}
```

两份作品 x 和 y 都需要一人。b 是 x 的作者，又在 y 的回避名单上，因此只有 a 能评这两份。a 的上限为 1。增加 b 的容量无法解决问题，可以增加一位合格评审，或在实际允许时提高 a 的上限。z 不受这组限制影响。

诊断默认分析原始请求。要检查已完成任务对剩余名额的影响，可运行下列命令。此例中 a 已评 x，无法再评 y，b 又是 y 的作者，因此 y 缺一人。

```sh
moon run cmd/main -- diagnose "$(cat examples/course.json)" "$(cat examples/fixed.json)"
```

总需求和缺额用十进制字符串表示。这里的缺额是无法避免的最少缺额，具体缺在哪份作品上可能随输入顺序改变。

## 本地验收

```sh
moon check --deny-warn
moon build
moon test
bash tests/cli.sh
moon package --list
```

程序退出码 0 表示完成，1 表示有缺额或核验问题，2 表示输入有误。评审人数与作品数之和最多为 512。编号区分大小写，同一人须始终使用同一个编号。
