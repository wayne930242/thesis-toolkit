# 形上學遊戲場 (Metaphysical Playground)

A codifiable framework for testing hyperintensional philosophical distinctions in Lean 4.

## 概述

形上學遊戲場是一個用 Lean 4 實現的可編程哲學工具，專門用於分析超內涵性（hyperintensional）哲學問題。它將抽象的形上學概念轉化為可操作、可驗證的程式模組。

## 內容

`metaphysicalPlayground.lean` 是唯一的程式檔，命名空間是 `MetaphysicalPlayground`；上一層的 `runMetaphysicalPlayground.lean` 是執行入口。

| 部分 | 主要定義 |
|---|---|
| 基礎本體論 | `EntityType`、`Individual`、`Property`（附本體論、模態、時間、認知四個維度的標籤）、`EssentialityRelation` |
| 模態框架 | `World`、`AccessibilityType`、`necessarily`、`possibly` |
| 本質與超內涵性 | `essence`、`is_essential`、`HyperintensionalAnalysis` |
| 基礎與解釋 | `GroundingFact`、`Explanation`、`calculate_explanatory_power` |
| 反事實 | `Counterfactual` |

本質是相對於實體類型定義的：`essence` 先查個體的類型，再從 `essentiality_relations` 找出對該類型本質的屬性。

### 定理

- `rationality_is_essential_to_socrates`：理性是蘇格拉底的本質屬性
- `set_membership_not_essential_to_socrates`：屬於 {蘇格拉底} 不是蘇格拉底的本質屬性（Kit Fine 的案例）
- `hyperintensional_distinction`：兩者的模態地位相同，本質地位不同
- `explanation_strength_ordering`：本質解釋的解釋力高於集合論解釋

## 如何運行

```bash
# 在 toolkit 根目錄
scripts/lean run metaphysical
```

## 理論意義

這個實現展示了：

1. **可編程的哲學**：抽象概念可以被精確建模
2. **可驗證的論證**：哲學論證可以被形式化證明
3. **超內涵的處理**：標準邏輯無法區分的概念可以被精細分析
4. **跨領域應用**：框架可以擴展到其他哲學問題

## 擴展性

這個框架可以進一步擴展來處理：
- 更複雜的模態邏輯
- 不可能世界語義學
- 其他超內涵案例
- 科學哲學應用
- 倫理學問題
