/// 接口路径常量 — 抽取自 `libapp.so` 字符串表（`fitnessApi/<method>` 共 154 条）。
///
/// 原工程使用 `Constant.apiNs + method` 拼接；这里为每条接口生成一个常量，
/// 避免业务层出现裸字符串。
class FitnessApi {
  FitnessApi._();

  static const String ns = 'fitnessApi/';

  // ── add ──
  static const String AddBodyData = 'addBodyData';
  static const String AddBodyMeasureRecord = 'addBodyMeasureRecord';
  static const String AddBodyMember = 'addBodyMember';
  static const String AddBodyPic = 'addBodyPic';
  static const String AddFastingState = 'addFastingState';
  static const String AddFoodRecord = 'addFoodRecord';
  static const String AddFoodRecordFromRecipe = 'addFoodRecordFromRecipe';
  static const String AddSportRecord = 'addSportRecord';
  static const String AddSportRecordFromRecipe = 'addSportRecordFromRecipe';

  // ── ai ──
  static const String AiCompositionAnalysisStream = 'aiCompositionAnalysisStream';
  static const String AiFoodHeftEstimate = 'aiFoodHeftEstimate';
  static const String AiFoodInfo = 'aiFoodInfo';
  static const String AiFoodPhoto = 'aiFoodPhoto';
  static const String AiFoodPhotoStream = 'aiFoodPhotoStream';
  static const String AiHealthAnalysisStream = 'aiHealthAnalysisStream';
  static const String AiHealthSummaryStream = 'aiHealthSummaryStream';
  static const String AiIngredientList = 'aiIngredientList';
  static const String AiIngredientListStream = 'aiIngredientListStream';

  // ── alipay ──
  static const String Alipay = 'alipay';

  // ── apply ──
  static const String ApplyInvoice = 'applyInvoice';

  // ── bind ──
  static const String BindDevice = 'bindDevice';
  static const String BindPhoneNumber = 'bindPhoneNumber';
  static const String BindQq = 'bindQq';
  static const String BindWechat = 'bindWechat';

  // ── cancel ──
  static const String CancelSaveRecipe = 'cancelSaveRecipe';

  // ── change ──
  static const String ChangeFastingPlan = 'changeFastingPlan';

  // ── collect ──
  static const String CollectFood = 'collectFood';

  // ── contribute ──
  static const String ContributeCustomFood = 'contributeCustomFood';
  static const String ContributeRecipe = 'contributeRecipe';

  // ── create ──
  static const String CreateAIRecipe = 'createAIRecipe';
  static const String CreateCustomFood = 'createCustomFood';
  static const String CreateCustomFoodHeft = 'createCustomFoodHeft';
  static const String CreateDiary = 'createDiary';
  static const String CreateOrUpdateCustomSport = 'createOrUpdateCustomSport';
  static const String CreateRecipe = 'createRecipe';

  // ── delete ──
  static const String DeleteAIReport = 'deleteAIReport';
  static const String DeleteAddress = 'deleteAddress';
  static const String DeleteBodyData = 'deleteBodyData';
  static const String DeleteBodyMember = 'deleteBodyMember';
  static const String DeleteCustomFood = 'deleteCustomFood';
  static const String DeleteCustomFoodHeft = 'deleteCustomFoodHeft';
  static const String DeleteCustomSport = 'deleteCustomSport';
  static const String DeleteDiary = 'deleteDiary';
  static const String DeleteFastingRecord = 'deleteFastingRecord';
  static const String DeleteRecord = 'deleteRecord';

  // ── destroy ──
  static const String DestroyAccount = 'destroyAccount';

  // ── edit ──
  static const String EditBodyPlan = 'editBodyPlan';
  static const String EditCaloriePlan = 'editCaloriePlan';
  static const String EditCustomFood = 'editCustomFood';
  static const String EditCustomFoodHeft = 'editCustomFoodHeft';
  static const String EditDiary = 'editDiary';
  static const String EditFoodRecord = 'editFoodRecord';
  static const String EditRecipe = 'editRecipe';
  static const String EditSportRecord = 'editSportRecord';
  static const String EditUser = 'editUser';

  // ── exchange ──
  static const String ExchangeIntegralProduct = 'exchangeIntegralProduct';
  static const String ExchangeInvitationRewards = 'exchangeInvitationRewards';

  // ── execute ──
  static const String ExecuteRecipe = 'executeRecipe';

  // ── get ──
  static const String Get7nyUpToken = 'get7nyUpToken';
  static const String GetAIReports = 'getAIReports';
  static const String GetActiveRecipe = 'getActiveRecipe';
  static const String GetAddressList = 'getAddressList';
  static const String GetAiLeftTimes = 'getAiLeftTimes';
  static const String GetAllBodyDataList = 'getAllBodyDataList';
  static const String GetAllMeasureRecordDataList = 'getAllMeasureRecordDataList';
  static const String GetBindDeviceList = 'getBindDeviceList';
  static const String GetBodyData = 'getBodyData';
  static const String GetBodyMeasureRecord = 'getBodyMeasureRecord';
  static const String GetBodyMemberList = 'getBodyMemberList';
  static const String GetBodyNewData = 'getBodyNewData';
  static const String GetBodyPlan = 'getBodyPlan';
  static const String GetCalorieAttachScope = 'getCalorieAttachScope';
  static const String GetCalorieHeapmap = 'getCalorieHeapmap';
  static const String GetCollectFoodList = 'getCollectFoodList';
  static const String GetCollectFoodTypeList = 'getCollectFoodTypeList';
  static const String GetConfig = 'getConfig';
  static const String GetConfigVersion = 'getConfigVersion';
  static const String GetConfigVipNew = 'getConfigVipNew';
  static const String GetContributeCustomRecord = 'getContributeCustomRecord';
  static const String GetCusFoodList = 'getCusFoodList';
  static const String GetCusHeftFoodList = 'getCusHeftFoodList';
  static const String GetCustomSportList = 'getCustomSportList';
  static const String GetDetailUser = 'getDetailUser';
  static const String GetDiaryByDay = 'getDiaryByDay';
  static const String GetDiaryList = 'getDiaryList';
  static const String GetDrinkTypeList = 'getDrinkTypeList';
  static const String GetFastingRecords = 'getFastingRecords';
  static const String GetFastingReport = 'getFastingReport';
  static const String GetFastingState = 'getFastingState';
  static const String GetFoodDetail = 'getFoodDetail';
  static const String GetFoodHeftList = 'getFoodHeftList';
  static const String GetFoodListByBrand2 = 'getFoodListByBrand2';
  static const String GetFoodListByTag = 'getFoodListByTag';
  static const String GetIntegralHistory = 'getIntegralHistory';
  static const String GetIntegralOrderList = 'getIntegralOrderList';
  static const String GetIntegralProductDetail = 'getIntegralProductDetail';
  static const String GetIntegralProductList = 'getIntegralProductList';
  static const String GetInvitationDetail = 'getInvitationDetail';
  static const String GetInvitationHistory = 'getInvitationHistory';
  static const String GetMineDynamicContent = 'getMineDynamicContent';
  static const String GetNutritionAnalysis = 'getNutritionAnalysis';
  static const String GetRecentlyFoodList = 'getRecentlyFoodList';
  static const String GetRecentlySportList = 'getRecentlySportList';
  static const String GetRechargeHistory = 'getRechargeHistory';
  static const String GetRecipeDetail = 'getRecipeDetail';
  static const String GetRecipeFieldInfo = 'getRecipeFieldInfo';
  static const String GetRecommendRecipes = 'getRecommendRecipes';
  static const String GetRecommendedCaloriePlan = 'getRecommendedCaloriePlan';
  static const String GetSavedRecipeList = 'getSavedRecipeList';
  static const String GetSmartScaleData = 'getSmartScaleData';
  static const String GetSmsCodeByBind = 'getSmsCodeByBind';
  static const String GetSmsCodeByDestroy = 'getSmsCodeByDestroy';
  static const String GetSmsCodeByLogin = 'getSmsCodeByLogin';
  static const String GetSportHeapmap = 'getSportHeapmap';
  static const String GetSportList = 'getSportList';
  static const String GetStatistics = 'getStatistics';
  static const String GetTotalRecordDay = 'getTotalRecordDay';
  static const String GetUserFieldInfo = 'getUserFieldInfo';
  static const String GetWeekSignList = 'getWeekSignList';

  // ── ios ──
  static const String IosPay = 'iosPay';

  // ── login ──
  static const String LoginByPhoneOneClick = 'loginByPhoneOneClick';
  static const String LoginByPhoneWithCode = 'loginByPhoneWithCode';
  static const String LoginByQq = 'loginByQq';
  static const String LoginByWechat = 'loginByWechat';
  static const String LoginOut = 'loginOut';

  // ── point ──
  static const String PointAction = 'pointAction';
  static const String PointActionSearch = 'pointActionSearch';

  // ── quick ──
  static const String QuickAfterRecord = 'quickAfterRecord';

  // ── re ──
  static const String ReSign = 'reSign';
  static const String RecordTimeBodyPic = 'recordTimeBodyPic';

  // ── remove ──
  static const String RemoveBodyPic = 'removeBodyPic';

  // ── save ──
  static const String SaveAddress = 'saveAddress';
  static const String SaveRecipeFromPub = 'saveRecipeFromPub';

  // ── score ──
  static const String ScoreAI = 'scoreAI';

  // ── search ──
  static const String SearchDiary = 'searchDiary';
  static const String SearchFood = 'searchFood';
  static const String SearchFoodFast = 'searchFoodFast';
  static const String SearchFoodWhenAdd = 'searchFoodWhenAdd';
  static const String SearchSport = 'searchSport';

  // ── set ──
  static const String SetDefaultAddress = 'setDefaultAddress';

  // ── sign ──
  static const String SignToday = 'signToday';

  // ── stop ──
  static const String StopRecipe = 'stopRecipe';

  // ── submit ──
  static const String SubmitFoodError = 'submitFoodError';

  // ── sync ──
  static const String SyncHealthKit = 'syncHealthKit';

  // ── un ──
  static const String UnBindQq = 'unBindQq';
  static const String UnBindWechat = 'unBindWechat';
  static const String UnbindDevice = 'unbindDevice';

  // ── update ──
  static const String UpdateBodyData = 'updateBodyData';
  static const String UpdateBodyMember = 'updateBodyMember';
  static const String UpdateDevice = 'updateDevice';
  static const String UpdateFasting = 'updateFasting';

  // ── view ──
  static const String ViewArticle = 'viewArticle';
  static const String ViewRank = 'viewRank';

  // ── wx ──
  static const String WxPrePay = 'wxPrePay';

  /// 全部接口（按原顺序）
  static const List<String> all = <String>[
    'addBodyData',
    'addBodyMeasureRecord',
    'addBodyMember',
    'addBodyPic',
    'addFastingState',
    'addFoodRecord',
    'addFoodRecordFromRecipe',
    'addSportRecord',
    'addSportRecordFromRecipe',
    'aiCompositionAnalysisStream',
    'aiFoodHeftEstimate',
    'aiFoodInfo',
    'aiFoodPhoto',
    'aiFoodPhotoStream',
    'aiHealthAnalysisStream',
    'aiHealthSummaryStream',
    'aiIngredientList',
    'aiIngredientListStream',
    'alipay',
    'applyInvoice',
    'bindDevice',
    'bindPhoneNumber',
    'bindQq',
    'bindWechat',
    'cancelSaveRecipe',
    'changeFastingPlan',
    'collectFood',
    'contributeCustomFood',
    'contributeRecipe',
    'createAIRecipe',
    'createCustomFood',
    'createCustomFoodHeft',
    'createDiary',
    'createOrUpdateCustomSport',
    'createRecipe',
    'deleteAIReport',
    'deleteAddress',
    'deleteBodyData',
    'deleteBodyMember',
    'deleteCustomFood',
    'deleteCustomFoodHeft',
    'deleteCustomSport',
    'deleteDiary',
    'deleteFastingRecord',
    'deleteRecord',
    'destroyAccount',
    'editBodyPlan',
    'editCaloriePlan',
    'editCustomFood',
    'editCustomFoodHeft',
    'editDiary',
    'editFoodRecord',
    'editRecipe',
    'editSportRecord',
    'editUser',
    'exchangeIntegralProduct',
    'exchangeInvitationRewards',
    'executeRecipe',
    'get7nyUpToken',
    'getAIReports',
    'getActiveRecipe',
    'getAddressList',
    'getAiLeftTimes',
    'getAllBodyDataList',
    'getAllMeasureRecordDataList',
    'getBindDeviceList',
    'getBodyData',
    'getBodyMeasureRecord',
    'getBodyMemberList',
    'getBodyNewData',
    'getBodyPlan',
    'getCalorieAttachScope',
    'getCalorieHeapmap',
    'getCollectFoodList',
    'getCollectFoodTypeList',
    'getConfig',
    'getConfigVersion',
    'getConfigVipNew',
    'getContributeCustomRecord',
    'getCusFoodList',
    'getCusHeftFoodList',
    'getCustomSportList',
    'getDetailUser',
    'getDiaryByDay',
    'getDiaryList',
    'getDrinkTypeList',
    'getFastingRecords',
    'getFastingReport',
    'getFastingState',
    'getFoodDetail',
    'getFoodHeftList',
    'getFoodListByBrand2',
    'getFoodListByTag',
    'getIntegralHistory',
    'getIntegralOrderList',
    'getIntegralProductDetail',
    'getIntegralProductList',
    'getInvitationDetail',
    'getInvitationHistory',
    'getMineDynamicContent',
    'getNutritionAnalysis',
    'getRecentlyFoodList',
    'getRecentlySportList',
    'getRechargeHistory',
    'getRecipeDetail',
    'getRecipeFieldInfo',
    'getRecommendRecipes',
    'getRecommendedCaloriePlan',
    'getSavedRecipeList',
    'getSmartScaleData',
    'getSmsCodeByBind',
    'getSmsCodeByDestroy',
    'getSmsCodeByLogin',
    'getSportHeapmap',
    'getSportList',
    'getStatistics',
    'getTotalRecordDay',
    'getUserFieldInfo',
    'getWeekSignList',
    'iosPay',
    'loginByPhoneOneClick',
    'loginByPhoneWithCode',
    'loginByQq',
    'loginByWechat',
    'loginOut',
    'pointAction',
    'pointActionSearch',
    'quickAfterRecord',
    'reSign',
    'recordTimeBodyPic',
    'removeBodyPic',
    'saveAddress',
    'saveRecipeFromPub',
    'scoreAI',
    'searchDiary',
    'searchFood',
    'searchFoodFast',
    'searchFoodWhenAdd',
    'searchSport',
    'setDefaultAddress',
    'signToday',
    'stopRecipe',
    'submitFoodError',
    'syncHealthKit',
    'unBindQq',
    'unBindWechat',
    'unbindDevice',
    'updateBodyData',
    'updateBodyMember',
    'updateDevice',
    'updateFasting',
    'viewArticle',
    'viewRank',
    'wxPrePay',
  ];

  /// 需要按 SSE 流式消费的接口
  static const List<String> streaming = <String>[
    'aiCompositionAnalysisStream',
    'aiFoodPhotoStream',
    'aiHealthAnalysisStream',
    'aiHealthSummaryStream',
    'aiIngredientListStream',
  ];
}