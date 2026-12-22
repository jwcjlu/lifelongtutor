# 五年级求 ∠B — mapping_notes 示例

演示思路：几何题在苏格拉底阶段用 `notebook` 皮肤；出片时把已 **mastered** 的检查点压成短 beat，把 **taught** 的平行线角关系展开成多 beat。

- `mapping_notes.json`： mastered / taught 混排，供 `check_mapping_notes.py` 校验。
- 完整 `session.json` 可后补；本目录仅展示 session→lesson 篇幅规划，不替代 `validate_session.py`。

校验：

```powershell
cd skills/edu-learn-then-explain
$env:PYTHONPATH = "."
python scripts/check_mapping_notes.py examples/angle-b/mapping_notes.json
```