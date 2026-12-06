# 03 · 后端接口协议还原

接口命名空间：`fitnessApi/<method>`，共 **154 条**。

> 路径从 `libapp.so` 字符串表直接提取（`docs/analysis/api_endpoints.txt` 为原始清单）。
> 请求由 `Dio` 发起，`Constant.apiNs + method` 拼接，网关基址 `https://api.calheal.com/`。

## 证据等级（重要）

本文混有两类信息，性质不同，请勿等同对待：

| 等级 | 含义 | 本文中的范围 |
|---|---|---|
| 🟢 **确证** | 逐字来自 `libapp.so` 字符串表，可用 `tools/decompile/04_api_endpoints.py` 复现 | 154 个接口名、`fitnessApi/` 命名空间、基址 `https://api.calheal.com/`、5 个 `*Stream` 接口（字符串表另有 `text/event-stream` 与 `data:` 解析逻辑） |
| 🟡 **推断** | 按方法名与同族命名规律归纳，**未在二进制中见到完整证据** | 分类归属（按 `get`/`add`/`ai`/`bind` 等前缀归类）、单条接口的语义（如 `changeFastingPlan` → 「切换断食计划」） |
| 🔴 **未知** | 无可靠依据 | 请求体字段结构（少数 key 在字符串表出现过，但完整的 body schema 未确证） |

**对复刻工程的影响**：`lib/constant/api_path.dart` 只保存接口名常量（🟢 部分），
本地无限制版不发起任何网络请求，因此 🟡 / 🔴 部分不影响交付正确性 ——
它们只是给出「如果将来要接自有后端，这个接口大概做什么」的参考。

---

## 通用约定

```http
POST https://api.calheal.com/fitnessApi/<method>
Content-Type: application/json
Authorization: <token>            # 登录后
```

响应包装：

```json
{ "code": 200, "msg": "success", "data": { } }
```

| code | 含义 |
|---|---|
| 200 | 成功 |
| 401 | 登录态失效（触发重新登录） |
| 其他 | 业务错误，`msg` 可直接提示 |

### SSE 流式接口

以下 5 个接口返回 `text/event-stream`，客户端按 `data:` 行增量解析：

- `aiCompositionAnalysisStream`
- `aiFoodPhotoStream`
- `aiHealthAnalysisStream`
- `aiHealthSummaryStream`
- `aiIngredientListStream`

---

## 身体数据 / 设备（22）

| method | 推断语义 |
|---|---|
| `addBodyData` | |
| `addBodyMeasureRecord` | |
| `addBodyMember` | |
| `addBodyPic` | |
| `bindDevice` | |
| `deleteBodyData` | |
| `deleteBodyMember` | |
| `editBodyPlan` | |
| `getAllBodyDataList` | |
| `getBindDeviceList` | |
| `getBodyData` | |
| `getBodyMeasureRecord` | |
| `getBodyMemberList` | |
| `getBodyNewData` | |
| `getBodyPlan` | |
| `getSmartScaleData` | |
| `recordTimeBodyPic` | |
| `removeBodyPic` | |
| `unbindDevice` | |
| `updateBodyData` | |
| `updateBodyMember` | |
| `updateDevice` | |

## 断食（7）

| method | 推断语义 |
|---|---|
| `addFastingState` | |
| `changeFastingPlan` | |
| `deleteFastingRecord` | |
| `getFastingRecords` | |
| `getFastingReport` | |
| `getFastingState` | |
| `updateFasting` | |

## 饮食 / 运动记录（42）

| method | 推断语义 |
|---|---|
| `addFoodRecord` | |
| `addSportRecord` | |
| `collectFood` | |
| `contributeCustomFood` | |
| `createCustomFood` | |
| `createCustomFoodHeft` | |
| `createDiary` | |
| `createOrUpdateCustomSport` | |
| `deleteCustomFood` | |
| `deleteCustomFoodHeft` | |
| `deleteCustomSport` | |
| `deleteDiary` | |
| `editCaloriePlan` | |
| `editCustomFood` | |
| `editCustomFoodHeft` | |
| `editDiary` | |
| `editFoodRecord` | |
| `editSportRecord` | |
| `getCalorieAttachScope` | |
| `getCalorieHeapmap` | |
| `getCollectFoodList` | |
| `getCollectFoodTypeList` | |
| `getCusFoodList` | |
| `getCusHeftFoodList` | |
| `getCustomSportList` | |
| `getDiaryByDay` | |
| `getDiaryList` | |
| `getFoodDetail` | |
| `getFoodHeftList` | |
| `getFoodListByBrand2` | |
| `getFoodListByTag` | |
| `getRecentlyFoodList` | |
| `getRecentlySportList` | |
| `getRecommendedCaloriePlan` | |
| `getSportHeapmap` | |
| `getSportList` | |
| `searchDiary` | |
| `searchFood` | |
| `searchFoodFast` | |
| `searchFoodWhenAdd` | |
| `searchSport` | |
| `submitFoodError` | |

## 食谱（15）

| method | 推断语义 |
|---|---|
| `addFoodRecordFromRecipe` | |
| `addSportRecordFromRecipe` | |
| `cancelSaveRecipe` | |
| `contributeRecipe` | |
| `createAIRecipe` | |
| `createRecipe` | |
| `editRecipe` | |
| `executeRecipe` | |
| `getActiveRecipe` | |
| `getRecipeDetail` | |
| `getRecipeFieldInfo` | |
| `getRecommendRecipes` | |
| `getSavedRecipeList` | |
| `saveRecipeFromPub` | |
| `stopRecipe` | |

## AI 能力（9）

| method | 推断语义 |
|---|---|
| `aiCompositionAnalysisStream` | |
| `aiFoodHeftEstimate` | |
| `aiFoodInfo` | |
| `aiFoodPhoto` | |
| `aiFoodPhotoStream` | |
| `aiHealthAnalysisStream` | |
| `aiHealthSummaryStream` | |
| `aiIngredientList` | |
| `aiIngredientListStream` | |

## 会员 / 支付 / 积分（11）

| method | 推断语义 |
|---|---|
| `alipay` | |
| `applyInvoice` | |
| `exchangeIntegralProduct` | |
| `getConfigVipNew` | |
| `getIntegralHistory` | |
| `getIntegralOrderList` | |
| `getIntegralProductDetail` | |
| `getIntegralProductList` | |
| `getRechargeHistory` | |
| `iosPay` | |
| `wxPrePay` | |

## 账号（5）

| method | 推断语义 |
|---|---|
| `bindPhoneNumber` | |
| `destroyAccount` | |
| `editUser` | |
| `getDetailUser` | |
| `getUserFieldInfo` | |

## 三方账号（4）

| method | 推断语义 |
|---|---|
| `bindQq` | |
| `bindWechat` | |
| `unBindQq` | |
| `unBindWechat` | |

## 其他（14）

| method | 推断语义 |
|---|---|
| `deleteAIReport` | |
| `deleteRecord` | |
| `getAIReports` | |
| `getAiLeftTimes` | |
| `getAllMeasureRecordDataList` | |
| `getContributeCustomRecord` | |
| `getDrinkTypeList` | |
| `getMineDynamicContent` | |
| `getNutritionAnalysis` | |
| `getStatistics` | |
| `getTotalRecordDay` | |
| `quickAfterRecord` | |
| `scoreAI` | |
| `syncHealthKit` | |

## 收货地址（4）

| method | 推断语义 |
|---|---|
| `deleteAddress` | |
| `getAddressList` | |
| `saveAddress` | |
| `setDefaultAddress` | |

## 签到 / 邀请 / 排行（9）

| method | 推断语义 |
|---|---|
| `exchangeInvitationRewards` | |
| `getInvitationDetail` | |
| `getInvitationHistory` | |
| `getWeekSignList` | |
| `pointAction` | |
| `pointActionSearch` | |
| `reSign` | |
| `signToday` | |
| `viewRank` | |

## 配置 / 存储（4）

| method | 推断语义 |
|---|---|
| `get7nyUpToken` | |
| `getConfig` | |
| `getConfigVersion` | |
| `viewArticle` | |

## 登录 / 验证码（8）

| method | 推断语义 |
|---|---|
| `getSmsCodeByBind` | |
| `getSmsCodeByDestroy` | |
| `getSmsCodeByLogin` | |
| `loginByPhoneOneClick` | |
| `loginByPhoneWithCode` | |
| `loginByQq` | |
| `loginByWechat` | |
| `loginOut` | |

---

## 完整清单（按原顺序）

```
fitnessApi/addBodyData
fitnessApi/addBodyMeasureRecord
fitnessApi/addBodyMember
fitnessApi/addBodyPic
fitnessApi/addFastingState
fitnessApi/addFoodRecord
fitnessApi/addFoodRecordFromRecipe
fitnessApi/addSportRecord
fitnessApi/addSportRecordFromRecipe
fitnessApi/aiCompositionAnalysisStream
fitnessApi/aiFoodHeftEstimate
fitnessApi/aiFoodInfo
fitnessApi/aiFoodPhoto
fitnessApi/aiFoodPhotoStream
fitnessApi/aiHealthAnalysisStream
fitnessApi/aiHealthSummaryStream
fitnessApi/aiIngredientList
fitnessApi/aiIngredientListStream
fitnessApi/alipay
fitnessApi/applyInvoice
fitnessApi/bindDevice
fitnessApi/bindPhoneNumber
fitnessApi/bindQq
fitnessApi/bindWechat
fitnessApi/cancelSaveRecipe
fitnessApi/changeFastingPlan
fitnessApi/collectFood
fitnessApi/contributeCustomFood
fitnessApi/contributeRecipe
fitnessApi/createAIRecipe
fitnessApi/createCustomFood
fitnessApi/createCustomFoodHeft
fitnessApi/createDiary
fitnessApi/createOrUpdateCustomSport
fitnessApi/createRecipe
fitnessApi/deleteAIReport
fitnessApi/deleteAddress
fitnessApi/deleteBodyData
fitnessApi/deleteBodyMember
fitnessApi/deleteCustomFood
fitnessApi/deleteCustomFoodHeft
fitnessApi/deleteCustomSport
fitnessApi/deleteDiary
fitnessApi/deleteFastingRecord
fitnessApi/deleteRecord
fitnessApi/destroyAccount
fitnessApi/editBodyPlan
fitnessApi/editCaloriePlan
fitnessApi/editCustomFood
fitnessApi/editCustomFoodHeft
fitnessApi/editDiary
fitnessApi/editFoodRecord
fitnessApi/editRecipe
fitnessApi/editSportRecord
fitnessApi/editUser
fitnessApi/exchangeIntegralProduct
fitnessApi/exchangeInvitationRewards
fitnessApi/executeRecipe
fitnessApi/get7nyUpToken
fitnessApi/getAIReports
fitnessApi/getActiveRecipe
fitnessApi/getAddressList
fitnessApi/getAiLeftTimes
fitnessApi/getAllBodyDataList
fitnessApi/getAllMeasureRecordDataList
fitnessApi/getBindDeviceList
fitnessApi/getBodyData
fitnessApi/getBodyMeasureRecord
fitnessApi/getBodyMemberList
fitnessApi/getBodyNewData
fitnessApi/getBodyPlan
fitnessApi/getCalorieAttachScope
fitnessApi/getCalorieHeapmap
fitnessApi/getCollectFoodList
fitnessApi/getCollectFoodTypeList
fitnessApi/getConfig
fitnessApi/getConfigVersion
fitnessApi/getConfigVipNew
fitnessApi/getContributeCustomRecord
fitnessApi/getCusFoodList
fitnessApi/getCusHeftFoodList
fitnessApi/getCustomSportList
fitnessApi/getDetailUser
fitnessApi/getDiaryByDay
fitnessApi/getDiaryList
fitnessApi/getDrinkTypeList
fitnessApi/getFastingRecords
fitnessApi/getFastingReport
fitnessApi/getFastingState
fitnessApi/getFoodDetail
fitnessApi/getFoodHeftList
fitnessApi/getFoodListByBrand2
fitnessApi/getFoodListByTag
fitnessApi/getIntegralHistory
fitnessApi/getIntegralOrderList
fitnessApi/getIntegralProductDetail
fitnessApi/getIntegralProductList
fitnessApi/getInvitationDetail
fitnessApi/getInvitationHistory
fitnessApi/getMineDynamicContent
fitnessApi/getNutritionAnalysis
fitnessApi/getRecentlyFoodList
fitnessApi/getRecentlySportList
fitnessApi/getRechargeHistory
fitnessApi/getRecipeDetail
fitnessApi/getRecipeFieldInfo
fitnessApi/getRecommendRecipes
fitnessApi/getRecommendedCaloriePlan
fitnessApi/getSavedRecipeList
fitnessApi/getSmartScaleData
fitnessApi/getSmsCodeByBind
fitnessApi/getSmsCodeByDestroy
fitnessApi/getSmsCodeByLogin
fitnessApi/getSportHeapmap
fitnessApi/getSportList
fitnessApi/getStatistics
fitnessApi/getTotalRecordDay
fitnessApi/getUserFieldInfo
fitnessApi/getWeekSignList
fitnessApi/iosPay
fitnessApi/loginByPhoneOneClick
fitnessApi/loginByPhoneWithCode
fitnessApi/loginByQq
fitnessApi/loginByWechat
fitnessApi/loginOut
fitnessApi/pointAction
fitnessApi/pointActionSearch
fitnessApi/quickAfterRecord
fitnessApi/reSign
fitnessApi/recordTimeBodyPic
fitnessApi/removeBodyPic
fitnessApi/saveAddress
fitnessApi/saveRecipeFromPub
fitnessApi/scoreAI
fitnessApi/searchDiary
fitnessApi/searchFood
fitnessApi/searchFoodFast
fitnessApi/searchFoodWhenAdd
fitnessApi/searchSport
fitnessApi/setDefaultAddress
fitnessApi/signToday
fitnessApi/stopRecipe
fitnessApi/submitFoodError
fitnessApi/syncHealthKit
fitnessApi/unBindQq
fitnessApi/unBindWechat
fitnessApi/unbindDevice
fitnessApi/updateBodyData
fitnessApi/updateBodyMember
fitnessApi/updateDevice
fitnessApi/updateFasting
fitnessApi/viewArticle
fitnessApi/viewRank
fitnessApi/wxPrePay
```