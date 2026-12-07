package
{
   import bitemycode.facebook.FBUser;
   import bitemycode.loader.LoaderQueue;
   import com.adobe.crypto.MD5;
   import com.utils.GF;
   import com.utils.Mixer;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.StageAlign;
   import flash.display.StageQuality;
   import flash.display.StageScaleMode;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.ProgressEvent;
   import flash.events.TimerEvent;
   import flash.external.ExternalInterface;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.system.Capabilities;
   import flash.system.Security;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.ui.ContextMenu;
   import flash.ui.ContextMenuItem;
   import flash.utils.Timer;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.Data;
   import ninjasaga.data.MissionData;
   import ninjasaga.data.StaticVariables;
   import ninjasaga.data.Timeline;
   import ninjasaga.linkage.AMFLoader;
   import ninjasaga.linkage.BattleDoc;
   import ninjasaga.linkage.ConfirmationDoc;
   import ninjasaga.linkage.DailyTask;
   import ninjasaga.linkage.DialogueDoc;
   import ninjasaga.linkage.LoginMenu;
   import ninjasaga.linkage.MapMissionDoc;
   import ninjasaga.linkage.PaymentStatus;
   import ninjasaga.linkage.Preloader;
   import ninjasaga.linkage.SelectCharMenu;
   import ninjasaga.linkage.panel.RRSelectCharMenu;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol3060")]
   public class NinjaSaga extends MovieClip
   {
      
      public static var swfObj:Object = {};
      
      public static var isTestMode:Boolean = false;
      
      public static var mobile_fb_uid:String = "";
      
      public static var mobile_fb_name:String = "";
      
      public static var mobile_fb_at:String = "";
      
      public static var mobile_fb_sig:String = "";
      
      public var ChildrenDays2018_icon:MovieClip;
      
      public var Easter2016MenuBtn:MovieClip;
      
      public var legendarySkill2016Btn:MovieClip;
      
      public var week201810_icon:MovieClip;
      
      public var untiyBtn:MovieClip;
      
      public var kageskillBtn:MovieClip;
      
      public var newDailyLoginStamp2017_icon:MovieClip;
      
      public var attentionBtn:MovieClip;
      
      public var loginMc:LoginMenu;
      
      public var Skill901_icon:MovieClip;
      
      public var tutorialMc:MovieClip;
      
      public var mcHolder:MovieClip;
      
      public var limitOffer20200805Btn:MovieClip;
      
      public var battleMc:BattleDoc;
      
      public var limitOfferBtn:MovieClip;
      
      public var limitOffer20200826Btn:MovieClip;
      
      public var amfLoader:AMFLoader;
      
      public var leftIconDown:SimpleButton;
      
      public var rightIconUp:SimpleButton;
      
      public var newYearPackage2016Btn:MovieClip;
      
      public var selectCharMC:SelectCharMenu;
      
      public var rr_selectCharMC:RRSelectCharMenu;
      
      public var menuHolder:MovieClip;
      
      public var Easter2020Btn:MovieClip;
      
      public var PackageBtn:MovieClip;
      
      public var PackageBtn3:MovieClip;
      
      public var Easter2017SkillPackage2_icon:MovieClip;
      
      public var Sakura2016EventBtn:MovieClip;
      
      public var Package4Btn:MovieClip;
      
      public var PackageBtn6:MovieClip;
      
      public var PackageBtn7:MovieClip;
      
      public var PackageBtn8:MovieClip;
      
      public var PackageBtn9:MovieClip;
      
      public var PackageBtn10:MovieClip;
      
      public var PackageBtn11:MovieClip;
      
      public var PackageBtn12:MovieClip;
      
      public var PackageBtn13:MovieClip;
      
      public var PackageBtn15:MovieClip;
      
      public var PackageBtn16:MovieClip;
      
      public var PackageBtn17:MovieClip;
      
      public var PackageBtn20:MovieClip;
      
      public var PackageBtn25:MovieClip;
      
      public var thanksgivingBtn:MovieClip;
      
      public var halloweenBtn:MovieClip;
      
      public var Christmas2014EventBtn:MovieClip;
      
      public var genzuBtn:MovieClip;
      
      public var tailedbeastBtn:MovieClip;
      
      public var PhantomClothesBtn:MovieClip;
      
      public var FatherDays2017_icon:MovieClip;
      
      public var newWishing2015tBtn:MovieClip;
      
      public var FatherDays2018_icon:MovieClip;
      
      public var SoccerFever2018Btn:MovieClip;
      
      public var SoccerPackageBtn:MovieClip;
      
      public var fatherdayBtn:MovieClip;
      
      public var MotherBtn:MovieClip;
      
      public var IronManClothesBtn:MovieClip;
      
      public var ValentineBtn:MovieClip;
      
      public var DiscordBtn:MovieClip;
      
      public var OlypmpicBtn:MovieClip;
      
      public var maskBtn:MovieClip;
      
      public var dailyRewardClaimToken201802Btn:MovieClip;
      
      public var TrialEmblemBtn:MovieClip;
      
      public var jouninexamBtn:MovieClip;
      
      public var attentionHolder:MovieClip;
      
      public var mapMissionMc:MapMissionDoc;
      
      public var engageHolder:MovieClip;
      
      public var welcome2014Btn:MovieClip;
      
      public var minikPromoBtn:MovieClip;
      
      public var dialogueMc:DialogueDoc;
      
      public var overlayHolder:MovieClip;
      
      public var panelHolder:MovieClip;
      
      public var resetNameHolder:MovieClip;
      
      public var logoMC:MovieClip;
      
      public var tutorialHintMc:MovieClip;
      
      public var confirmationMc:ConfirmationDoc;
      
      public var preloader:Preloader;
      
      public var popupHolder:MovieClip;
      
      public var dailyTaskMc:DailyTask;
      
      public var rightIconDown:SimpleButton;
      
      public var rouletteHolder:MovieClip;
      
      public var easter2017GashapontBtn:MovieClip;
      
      public var eventPopupHolder:MovieClip;
      
      public var inviteRewardHolder:MovieClip;
      
      public var GodSnapBtn:MovieClip;
      
      public var limited_offer_201901:MovieClip;
      
      public var yahooXmasDailyGiftBtn:MovieClip;
      
      public var mapHolder:MovieClip;
      
      public var sakura2020Btn:MovieClip;
      
      public var Easter2018Btn:MovieClip;
      
      public var isLearnSkillBtn:MovieClip;
      
      public var examBtn:MovieClip;
      
      public var popupAdminMessage:MovieClip;
      
      public var battleEffectMc:MovieClip;
      
      public var resetSkillHolder:MovieClip;
      
      public var hintsMc:MovieClip;
      
      public var leftIconUp:SimpleButton;
      
      public var dailyRewardClaimMaintenanceBtn:MovieClip;
      
      public var event2017_icon:MovieClip;
      
      public var senninExamBtn:MovieClip;
      
      public var MysteriousMerchant_icon:MovieClip;
      
      public var chuninexamBtn:MovieClip;
      
      public var bgMC:MovieClip;
      
      private var codeLibrary:MovieClip;
      
      private var networkLibrary:MovieClip;
      
      public var engageMc:MovieClip;
      
      public var mapMc:MovieClip;
      
      public var mapMenuMc:MovieClip;
      
      public var popupMc:MovieClip;
      
      private var validTimer:Timer;
      
      private var loginCompleted:Boolean = false;
      
      private var devTest:Boolean = false;
      
      private var fpsTxt:TextField;
      
      private var frames:int = 0;
      
      private var curTimer:Number = 0;
      
      private var prevTimer:Number = 0;
      
      internal var i:uint = 0;
      
      internal var security_filename:String = null;
      
      public var webViewANE:Object;
      
      private var freSharpANE:Object;
      
      private var freSwiftANE:Object;
      
      public var stageWebView:Object;
      
      private var lastReloadTime:int = 0;
      
      private var webViewParked:Boolean = false;
      
      private var pendingWebViewJs:String = null;
      
      private var isAIRApp:Boolean = false;
      
      private var isDesktop:Boolean = false;
      
      private var isMobile:Boolean = false;
      
      private var isWeb:Boolean = false;
      
      public var isEmulator:Boolean = false;
      
      public var isMinimal:Boolean = false;
      
      public var isLocal:Boolean = false;
      
      public var websiteUrl:String = "";
      
      public var isFont:Boolean = false;
      
      public var isQuality:String = "high";
      
      private var puffinViewHeight:Number = 575;
      
      public var sns:String = "";
      
      public function NinjaSaga()
      {
         var os:String;
         var FreSharpClass:Class;
         var FreSwiftClass:Class;
         var currentUrl:String;
         var paramCdn:String = null;
         var paramServer:String = null;
         var paramWebsite:String = null;
         var paramCacheBust:String = null;
         addFrameScript(0,this.frame1,5,this.frame6,10,this.frame11,15,this.frame16,21,this.frame22,25,this.frame26,30,this.frame31,35,this.frame36,40,this.frame41,45,this.frame46,50,this.frame51,55,this.frame56);
         os = null;
         FreSharpClass = null;
         FreSwiftClass = null;
         currentUrl = null;
         this.fpsTxt = new TextField();
         this.isAIRApp = Security.sandboxType == "application";
         if(this.isAIRApp)
         {
            os = Capabilities.os.toLowerCase();
            if(os.indexOf("win") >= 0 || os.indexOf("mac") >= 0)
            {
               this.isDesktop = true;
               this.isMobile = false;
               trace("NS: Platform detected -> DESKTOP AIR (WebViewANE)");
            }
            else
            {
               this.isDesktop = false;
               this.isMobile = true;
               trace("NS: Platform detected -> MOBILE AIR (StageWebView)");
            }
         }
         else
         {
            this.isWeb = true;
            this.isDesktop = false;
            this.isMobile = false;
            trace("NS: Platform detected -> WEB / BROWSER");
            try
            {
               ExternalInterface.call("console.log","NinjaSaga Flash Init");
            }
            catch(e:Error)
            {
            }
         }
         if(this.isDesktop)
         {
            try
            {
               FreSharpClass = getDefinitionByName("com.tuarua.FreSharp") as Class;
               FreSwiftClass = getDefinitionByName("com.tuarua.FreSwift") as Class;
               if(FreSharpClass)
               {
                  this.freSharpANE = new FreSharpClass();
                  Out.debug("WebView","FreSharp ANE constructed (its native context failure, if any, is only trace()d by the ANE itself)");
               }
               if(FreSwiftClass)
               {
                  this.freSwiftANE = new FreSwiftClass();
               }
            }
            catch(e:Error)
            {
               trace("FreSharp/Swift missing (Expected if not packaging)");
            }
         }
         try
         {
            currentUrl = String(this.loaderInfo.loaderURL);
            Out.enabled = String(this.loaderInfo.parameters.debug_log) == "1";
            if(this.loaderInfo.parameters.emulator)
            {
               this.isEmulator = true;
            }
            if(this.loaderInfo.parameters.minimal)
            {
               this.isMinimal = true;
            }
            if(this.loaderInfo.parameters.quality)
            {
               this.isQuality = this.loaderInfo.parameters.quality;
            }
            if(this.loaderInfo.parameters.font)
            {
               this.isFont = true;
            }
            paramCdn = this.loaderInfo.parameters.cdn ? String(this.loaderInfo.parameters.cdn) : "";
            paramServer = this.loaderInfo.parameters.server ? String(this.loaderInfo.parameters.server) : "";
            paramWebsite = this.loaderInfo.parameters.website ? String(this.loaderInfo.parameters.website) : "";
            paramCacheBust = this.loaderInfo.parameters.cache_bust != null ? String(this.loaderInfo.parameters.cache_bust) : "";
            Data.CACHE_BUST = paramCacheBust == "1" || paramCacheBust == "true";
            Out.debug("isLocal","currentUrl=" + currentUrl + " paramCdn=" + paramCdn + " paramServer=" + paramServer + " paramWebsite=" + paramWebsite + " cacheBust=" + Data.CACHE_BUST);
            if(currentUrl.indexOf("localhost") != -1 || currentUrl.indexOf("127.0.0.1") != -1 || currentUrl.indexOf("172.26.214.69") != -1 || currentUrl.indexOf("file://") == 0 || paramCdn.indexOf("localhost") != -1 || paramCdn.indexOf("127.0.0.1") != -1 || paramServer.indexOf("localhost") != -1 || paramServer.indexOf("127.0.0.1") != -1)
            {
               this.isLocal = true;
               Data.STATIC_SERVER = "https://localhost/Ninja%20Saga/web/";
               Data.AMF_SERVER = "https://localhost/Ninja%20Saga/engine/server/php/";
               this.sns = "https://localhost/Ninja%20Saga/web/graph.php?uid=";
            }
            else
            {
               Data.STATIC_SERVER = "https://cdn.ninjasaga.cc/cdn/";
               Data.AMF_SERVER = "https://amf.ninjasaga.cc/";
               this.sns = "https://ninjasaga.cc/graph.php?uid=";
            }
            if(paramCdn)
            {
               Data.STATIC_SERVER = paramCdn;
            }
            if(paramServer)
            {
               Data.AMF_SERVER = paramServer;
            }
            this.websiteUrl = paramWebsite ? paramWebsite : (this.isLocal ? "https://localhost/Ninja%20Saga/web/" : "https://ninjasaga.cc/");
            if(this.websiteUrl.charAt(this.websiteUrl.length - 1) != "/")
            {
               this.websiteUrl += "/";
            }
            Out.debug("server","SELECTED STATIC_SERVER=" + Data.STATIC_SERVER + " AMF_SERVER=" + Data.AMF_SERVER + " websiteUrl=" + this.websiteUrl + " isLocal=" + this.isLocal);
         }
         catch(e:Error)
         {
            Out.debug("isLocal","ERROR " + e.message);
         }
         super();
         this.initializeGame();
      }
      
      public function emuData() : String
      {
         return "jFdGnPwVxYbQaEuIoMk";
      }
      
      public function emuMix(param1:String, param2:String) : String
      {
         var _loc3_:int = param2.length;
         if(_loc3_ == 0)
         {
            return param1;
         }
         var _loc4_:String = "";
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc6_ = (param1.charCodeAt(_loc5_) ^ param2.charCodeAt((_loc5_ * _loc5_ + 5) % _loc3_) ^ 7 * _loc5_ & 0xFF) & 0xFF;
            _loc6_ = (_loc6_ >> 1 | _loc6_ << 7) & 0xFF;
            _loc4_ += String.fromCharCode(_loc6_);
            _loc5_++;
         }
         return _loc4_;
      }
      
      public function emuMixC(param1:String, param2:String) : String
      {
         var _loc3_:int = param2.length;
         if(_loc3_ == 0)
         {
            return param1;
         }
         var _loc4_:String = "";
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc6_ = param1.charCodeAt(_loc5_) - param2.charCodeAt((_loc5_ * _loc5_ + _loc5_) % _loc3_) - (5 * _loc5_ & 0xFF) & 0xFF;
            _loc6_ = (_loc6_ << 1 | _loc6_ >> 7) & 0xFF;
            _loc4_ += String.fromCharCode(_loc6_);
            _loc5_++;
         }
         return _loc4_;
      }
      
      public function emuTheme() : String
      {
         return LoaderQueue.theme();
      }
      
      public function emuPace(param1:Array, param2:int) : void
      {
         LoaderQueue.pace(param1,param2);
      }
      
      public function emuFrameRate(param1:*, param2:Array, param3:int) : String
      {
         return LoaderQueue.frame(param1,param2,param3);
      }
      
      public function _qb(param1:String, param2:String) : String
      {
         var _loc3_:String = "";
         var _loc4_:* = int(param1.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ += param1.charAt(_loc4_);
            _loc4_--;
         }
         if(param2.length == 0)
         {
            return _loc3_;
         }
         var _loc5_:String = "";
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc7_ = _loc3_.charCodeAt(_loc6_) + param2.charCodeAt((_loc6_ * 3 + 1) % param2.length) & 0xFF;
            _loc7_ = ((_loc7_ & 0x0F) << 4 | (_loc7_ & 0xF0) >> 4) & 0xFF;
            _loc5_ += String.fromCharCode(_loc7_);
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function _qb2(param1:String, param2:String) : String
      {
         var _loc8_:String = null;
         var _loc3_:* = 0;
         if(param2.length == 0)
         {
            _loc8_ = "";
            _loc3_ = int(param1.length - 1);
            while(_loc3_ >= 0)
            {
               _loc8_ += param1.charAt(_loc3_);
               _loc3_--;
            }
            return _loc8_;
         }
         var _loc4_:String = "";
         var _loc5_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc4_ += String.fromCharCode((param1.charCodeAt(_loc5_) ^ param2.charCodeAt(2 * _loc5_ % param2.length)) & 0xFF);
            _loc5_++;
         }
         var _loc6_:String = "";
         var _loc7_:* = int(_loc4_.length - 1);
         while(_loc7_ >= 0)
         {
            _loc6_ += _loc4_.charAt(_loc7_);
            _loc7_--;
         }
         return _loc6_;
      }
      
      public function _zb(param1:String, param2:String) : String
      {
         var _loc3_:String = "";
         var _loc4_:* = int(param1.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ += param1.charAt(_loc4_);
            _loc4_--;
         }
         if(param2.length == 0)
         {
            return _loc3_;
         }
         var _loc5_:String = "";
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc7_ = _loc3_.charCodeAt(_loc6_) + param2.charCodeAt((_loc6_ + 7) % param2.length) - _loc6_ & 0xFF;
            _loc5_ += String.fromCharCode(_loc7_);
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function _zb2(param1:String, param2:String) : String
      {
         var _loc8_:String = null;
         var _loc3_:* = 0;
         if(param2.length == 0)
         {
            _loc8_ = "";
            _loc3_ = int(param1.length - 1);
            while(_loc3_ >= 0)
            {
               _loc8_ += param1.charAt(_loc3_);
               _loc3_--;
            }
            return _loc8_;
         }
         var _loc4_:String = "";
         var _loc5_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc4_ += String.fromCharCode((param1.charCodeAt(_loc5_) ^ param2.charCodeAt(3 * _loc5_ % param2.length) ^ _loc5_ & 0xFF) & 0xFF);
            _loc5_++;
         }
         var _loc6_:String = "";
         var _loc7_:* = int(_loc4_.length - 1);
         while(_loc7_ >= 0)
         {
            _loc6_ += _loc4_.charAt(_loc7_);
            _loc7_--;
         }
         return _loc6_;
      }
      
      public function _cb(param1:String, param2:String) : String
      {
         var _loc3_:String = "";
         var _loc4_:* = int(param1.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ += param1.charAt(_loc4_);
            _loc4_--;
         }
         if(param2.length == 0)
         {
            return _loc3_;
         }
         var _loc5_:String = "";
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc5_ += String.fromCharCode((_loc3_.charCodeAt(_loc6_) ^ param2.charCodeAt(2 * _loc6_ % param2.length) ^ 3 * _loc6_ & 0xFF) & 0xFF);
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function _msc(param1:String, param2:String) : String
      {
         var _loc3_:String = "";
         var _loc4_:* = int(param1.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ += param1.charAt(_loc4_);
            _loc4_--;
         }
         if(param2.length == 0)
         {
            return _loc3_;
         }
         var _loc5_:String = "";
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc5_ += String.fromCharCode((_loc3_.charCodeAt(_loc6_) ^ param2.charCodeAt(3 * _loc6_ % param2.length) ^ 5 * _loc6_ & 0xFF) & 0xFF);
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function _uc(param1:String, param2:String) : String
      {
         var _loc3_:String = "";
         var _loc4_:* = int(param1.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ += param1.charAt(_loc4_);
            _loc4_--;
         }
         if(param2.length == 0)
         {
            return _loc3_;
         }
         var _loc5_:String = "";
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc5_ += String.fromCharCode((_loc3_.charCodeAt(_loc6_) ^ param2.charCodeAt(4 * _loc6_ % param2.length) ^ 7 * _loc6_ & 0xFF) & 0xFF);
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function _fc(param1:String, param2:String) : String
      {
         var _loc3_:String = "";
         var _loc4_:* = int(param1.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ += param1.charAt(_loc4_);
            _loc4_--;
         }
         if(param2.length == 0)
         {
            return _loc3_;
         }
         var _loc5_:String = "";
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc5_ += String.fromCharCode((_loc3_.charCodeAt(_loc6_) ^ param2.charCodeAt(6 * _loc6_ % param2.length) ^ 11 * _loc6_ & 0xFF) & 0xFF);
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function _sb(param1:String, param2:String) : String
      {
         var _loc3_:String = "";
         var _loc4_:* = int(param1.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ += param1.charAt(_loc4_);
            _loc4_--;
         }
         if(param2.length == 0)
         {
            return _loc3_;
         }
         var _loc5_:String = "";
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc7_ = _loc3_.charCodeAt(_loc6_) + param2.charCodeAt((2 * _loc6_ + 1) % param2.length) + _loc6_ & 0xFF;
            _loc7_ = ((_loc7_ & 0x0F) << 4 | (_loc7_ & 0xF0) >> 4) & 0xFF;
            _loc5_ += String.fromCharCode(_loc7_);
            _loc6_++;
         }
         return _loc5_;
      }
      
      private function webViewUrl(param1:String = "") : String
      {
         return this.websiteUrl + "?minimal&air" + param1 + "&server=" + encodeURIComponent(Data.AMF_SERVER);
      }
      
      private function initWebView() : void
      {
         if(this.isWeb)
         {
            return;
         }
         if(this.isDesktop)
         {
            this.initWebViewANE();
         }
         else if(this.isMobile)
         {
            this.initStageWebView();
         }
      }
      
      private function initStageWebView() : void
      {
         var StageWebViewClass:Class = null;
         if(this.stageWebView != null)
         {
            return;
         }
         try
         {
            StageWebViewClass = getDefinitionByName("flash.media.StageWebView") as Class;
            if(StageWebViewClass)
            {
               this.stageWebView = new StageWebViewClass();
               this.stageWebView.viewPort = new Rectangle(0,0,stage.stageWidth,stage.stageHeight);
               this.stageWebView.stage = this.stage;
               this.stageWebView.addEventListener("locationChanging",this.onMobileLocationChange);
               this.stageWebView.addEventListener("error",this.onMobileWebViewError);
               this.stageWebView.loadURL(this.webViewUrl());
            }
         }
         catch(e:Error)
         {
            Out.error("WebView","StageWebView init failed: " + e.message);
         }
      }
      
      private function onMobileLocationChange(param1:Event) : void
      {
         var _loc2_:String = param1["location"];
         if(_loc2_.indexOf("nsdata://") == 0)
         {
            param1.preventDefault();
            this.handleNsDataUrl(_loc2_);
         }
      }
      
      private function onMobileWebViewError(param1:Event) : void
      {
         Out.error("WebView","StageWebView reported an error");
      }
      
      private function initWebViewANE() : void
      {
         var WebViewClass:Class = null;
         var WebViewEventClass:Class = null;
         var initUrl:String = null;
         WebViewClass = null;
         var SettingsClass:Class = null;
         WebViewEventClass = null;
         initUrl = this.webViewUrl();
         Out.debug("WebView","initWebViewANE isLocal=" + this.isLocal + " url=" + initUrl);
         if(this.webViewANE != null)
         {
            return;
         }
         try
         {
            Out.debug("WebView","step 1: resolving ANE classes");
            WebViewClass = getDefinitionByName("com.tuarua.WebView") as Class;
            SettingsClass = getDefinitionByName("com.tuarua.webview.Settings") as Class;
            WebViewEventClass = getDefinitionByName("com.tuarua.webview.WebViewEvent") as Class;
            Out.debug("WebView","step 2: classes resolved, scheduling init in 500ms");
            setTimeout(function():void
            {
               var bounds:Rectangle = null;
               var settings:Object = null;
               var localANE:Object = null;
               try
               {
                  Out.debug("WebView","step 3: timer fired, reading bounds");
                  bounds = getBounds(stage);
                  if(bounds.width < 100 || bounds.height < 100)
                  {
                     bounds = new Rectangle(0,0,stage.stageWidth,stage.stageHeight);
                  }
                  Out.debug("WebView","step 4: bounds " + bounds.width + "x" + bounds.height + ", creating Settings");
                  settings = new SettingsClass();
                  settings.cacheEnabled = true;
                  try
                  {
                     Out.debug("WebView","step 5: calling WebView.shared()");
                     localANE = WebViewClass["shared"]();
                     Out.debug("WebView","step 6: shared() returned, calling init() - CEF starts here");
                     localANE.init(stage,bounds,new URLRequest(initUrl),settings,1,4294967295);
                  }
                  catch(initErr:Error)
                  {
                     if(Boolean(initErr.message) && initErr.message.indexOf("Cef.Initialize") >= 0)
                     {
                        Out.error("WebView","CEF already initialized, skipping webview wiring this load");
                        webViewANE = null;
                        return;
                     }
                     throw initErr;
                  }
                  Out.debug("WebView","step 7: init() returned, wiring callbacks");
                  webViewANE = localANE;
                  webViewANE.addCallback("onNsDataFromJS",onNsDataFromJS);
                  webViewANE.visible = true;
                  webViewANE.addEventListener(WebViewEventClass.ON_DOWNLOAD_COMPLETE,onWebViewLoadComplete);
                  webViewANE.addEventListener(WebViewEventClass.ON_FAIL,onWebViewError);
                  webViewANE.addEventListener(WebViewEventClass.ON_PROPERTY_CHANGE,onPropertyChange);
                  try
                  {
                     webViewANE.addEventListener(WebViewEventClass.ON_CONSOLE_MESSAGE,onWebViewConsole);
                  }
                  catch(consoleErr:Error)
                  {
                  }
                  stage.addEventListener(Event.RESIZE,updateWebViewViewport);
                  forceUpdateViewport();
                  Out.debug("WebView","step 8: ANE ready, waiting for page load");
               }
               catch(err:Error)
               {
                  Out.error("WebView","ANE init failed: " + err.message + " | ExtensionContext could not be created. On a 32-bit build this is almost always the 32-bit (x86) Visual C++ 2015-2022 runtime: missing from SysWOW64, or a 64-bit msvcp140/vcruntime140 copy sitting in the game folder.");
                  webViewANE = null;
                  showWebViewInitError(err.message);
               }
            },500);
         }
         catch(e:Error)
         {
            Out.error("WebView","ANE classes not found (com.tuarua.WebView). Extension missing from the package, or CefSharp.Core.Runtime.dll could not load its VC++ runtime dependencies.");
            this.showWebViewInitError("com.tuarua.WebView missing: " + e.message);
         }
      }
      
      private function showWebViewInitError(param1:String) : void
      {
         var _loc2_:String = null;
         Out.error("WebView","showWebViewInitError: " + param1);
         try
         {
            _loc2_ = AppData.lang == AppData.ZH ? "遊戲無法啟動內建瀏覽器，因此無法顯示登入頁面。<br>請安裝 Microsoft Visual C++ 2015-2022 可轉散發套件 (x86, 32 位元) 以及 .NET Framework 4.8，然後重新啟動遊戲。" : "The game could not start its built-in browser, so the login page cannot be shown.<br>Please install the Microsoft Visual C++ 2015-2022 Redistributable (x86, 32-bit) and .NET Framework 4.8, then start the game again.";
            _loc2_ += "<br><font size=\'11\'>https://aka.ms/vs/17/release/vc_redist.x86.exe</font><br><font size=\'10\' color=\'#999999\'>" + param1 + "</font>";
            Central.main.onError("1100",_loc2_);
         }
         catch(e:Error)
         {
            Out.error("WebView","showWebViewInitError fallback: " + e.message);
         }
      }
      
      private function onNsDataFromJS(param1:Object) : void
      {
         if(!this.isDesktop)
         {
            return;
         }
         var _loc2_:String = "";
         if(param1 is String)
         {
            _loc2_ = param1 as String;
         }
         else if(Boolean(param1 && param1.hasOwnProperty("args")) && Boolean(param1.args is Array) && param1.args.length > 0)
         {
            _loc2_ = param1.args[0];
         }
         if(Boolean(_loc2_) && _loc2_.indexOf("nsdata://") == 0)
         {
            this.handleNsDataUrl(_loc2_);
         }
      }
      
      private function handleNsDataUrl(param1:String) : void
      {
         var encodedData:String = null;
         var reloadUrl1:String = null;
         var reloadUrl2:String = null;
         var currentTime:int = 0;
         var decodedData:String = null;
         var parts:Array = null;
         var url:String = param1;
         if(this.isDesktop && Boolean(this.webViewANE))
         {
            try
            {
               this.webViewANE.stopLoading();
            }
            catch(e:*)
            {
            }
         }
         encodedData = url.replace("nsdata://","");
         if(encodedData == "session_expired" || encodedData == "notloggedin" || encodedData == "error")
         {
            currentTime = getTimer();
            if(currentTime - this.lastReloadTime < 3000)
            {
               if(this.isDesktop && Boolean(this.webViewANE))
               {
                  try
                  {
                     this.webViewANE.deleteCookies();
                  }
                  catch(e:*)
                  {
                  }
               }
               reloadUrl1 = this.webViewUrl("&noreauth=1");
               setTimeout(function():void
               {
                  reloadWebView(reloadUrl1);
               },3000);
               return;
            }
            this.lastReloadTime = currentTime;
            if(this.isDesktop && Boolean(this.webViewANE))
            {
               try
               {
                  this.webViewANE.deleteCookies();
               }
               catch(e:*)
               {
               }
            }
            this.reloadWebView(this.webViewUrl("&noreauth=1"));
            this.showWebView("");
            return;
         }
         if(encodedData == "close_webview")
         {
            this.hideWebView();
            return;
         }
         try
         {
            decodedData = this.base64Decode(encodedData);
            parts = decodedData.split("|||");
            if(parts.length != 4)
            {
               return;
            }
            NinjaSaga.mobile_fb_uid = parts[0];
            NinjaSaga.mobile_fb_name = parts[1];
            NinjaSaga.mobile_fb_at = parts[2];
            NinjaSaga.mobile_fb_sig = parts[3];
            try
            {
               Central.main.ACCESS_TOKEN = NinjaSaga.mobile_fb_at;
            }
            catch(e:*)
            {
            }
            Central.sns.fbConnector.setAccessToken(NinjaSaga.mobile_fb_at,this.sns);
            this.hideWebView();
            reloadUrl2 = this.webViewUrl("&noreauth=1");
            setTimeout(function():void
            {
               reloadWebView(reloadUrl2);
            },500);
            this.addEventListener(Event.ENTER_FRAME,this.proceedWithLoginAfterDelay);
         }
         catch(err:Error)
         {
            trace("Login Parse Error");
         }
      }
      
      private function reloadWebView(param1:String) : void
      {
         if(this.webViewParked)
         {
            return;
         }
         if(this.isDesktop && Boolean(this.webViewANE))
         {
            this.webViewANE.load(new URLRequest(param1));
         }
         else if(this.isMobile && Boolean(this.stageWebView))
         {
            this.stageWebView.loadURL(param1);
         }
      }
      
      public function showWebView(param1:Object) : void
      {
         var json:String = null;
         var js:String = null;
         js = null;
         var pTopLeft:Point = null;
         var pBotRight:Point = null;
         var viewW:int = 0;
         var viewH:int = 0;
         var message:Object = param1;
         Out.debug("showWebView"," Start");
         if(this.isWeb)
         {
            return;
         }
         Out.debug("showWebView"," enter");
         if(Boolean(message is Object) && Boolean(message) && message.action == "logout")
         {
            this.disconnectFromMatch("showWebView(logout)");
         }
         if(message is Object)
         {
            try
            {
               message.server = Data.AMF_SERVER;
               message.cdn = Data.STATIC_SERVER;
            }
            catch(e:Error)
            {
            }
         }
         Out.debug("showWebView","SELECTED server=" + Data.AMF_SERVER + " cdn=" + Data.STATIC_SERVER + " action=" + (Boolean(message) && Boolean(message.action) ? message.action : "(none)"));
         json = JSON.stringify(message);
         js = "parent.postMessage(" + json + ", \'*\');";
         Out.debug("showWebView",json);
         if(this.webViewParked)
         {
            this.wakeWebView(json);
            return;
         }
         this.forceUpdateViewport();
         if(this.isDesktop && Boolean(this.webViewANE))
         {
            pTopLeft = localToGlobal(new Point(0,0));
            pBotRight = localToGlobal(new Point(960,575));
            viewW = pBotRight.x - pTopLeft.x < 1 ? stage.stageWidth : int(pBotRight.x - pTopLeft.x);
            viewH = pBotRight.y - pTopLeft.y < 1 ? stage.stageHeight : int(pBotRight.y - pTopLeft.y);
            this.webViewANE.viewPort = new Rectangle(pTopLeft.x,pTopLeft.y,viewW,viewH);
            setTimeout(function():void
            {
               try
               {
                  webViewANE.callJavascriptFunction("eval",null,js);
               }
               catch(err:Error)
               {
               }
            },300);
         }
         else if(this.isMobile && Boolean(this.stageWebView))
         {
            this.stageWebView.viewPort = new Rectangle(0,0,stage.stageWidth,stage.stageHeight);
            try
            {
               this.stageWebView.loadURL("javascript:" + js);
            }
            catch(err:Error)
            {
            }
         }
      }
      
      private function hideWebView() : void
      {
         if(this.isWeb)
         {
            return;
         }
         if(this.isDesktop && Boolean(this.webViewANE))
         {
            this.webViewANE.viewPort = new Rectangle(0,-stage.stageHeight,stage.stageWidth,stage.stageHeight);
         }
         else if(this.isMobile && Boolean(this.stageWebView))
         {
            this.stageWebView.viewPort = new Rectangle(0,-stage.stageHeight,stage.stageWidth,stage.stageHeight);
         }
         this.parkWebView();
      }
      
      private function parkWebView() : void
      {
         if(!this.isMobile)
         {
            return;
         }
         this.webViewParked = true;
         this.pendingWebViewJs = null;
         if(this.isMobile && Boolean(this.stageWebView))
         {
            try
            {
               this.stageWebView.removeEventListener("locationChanging",this.onMobileLocationChange);
               this.stageWebView.removeEventListener("error",this.onMobileWebViewError);
               this.stageWebView.removeEventListener(Event.COMPLETE,this.onMobileWebViewLoaded);
               this.stageWebView.stop();
               this.stageWebView.stage = null;
               this.stageWebView.dispose();
            }
            catch(e:*)
            {
            }
            this.stageWebView = null;
         }
         else if(this.isDesktop && Boolean(this.webViewANE))
         {
            try
            {
               this.webViewANE.load(new URLRequest("about:blank"));
            }
            catch(e2:*)
            {
            }
         }
      }
      
      private function wakeWebView(param1:String) : void
      {
         var pTopLeft:Point = null;
         var pBotRight:Point = null;
         var viewW:int = 0;
         var viewH:int = 0;
         var json:String = param1;
         var StageWebViewClass:Class = null;
         var wakeUrl:String = this.webViewUrl("&noreauth=1&airmsg=" + encodeURIComponent(json));
         this.webViewParked = false;
         this.pendingWebViewJs = null;
         Out.debug("WebView","wakeWebView " + wakeUrl);
         if(this.isMobile)
         {
            try
            {
               if(this.stageWebView == null)
               {
                  StageWebViewClass = getDefinitionByName("flash.media.StageWebView") as Class;
                  this.stageWebView = new StageWebViewClass();
                  this.stageWebView.stage = this.stage;
                  this.stageWebView.addEventListener("locationChanging",this.onMobileLocationChange);
                  this.stageWebView.addEventListener("error",this.onMobileWebViewError);
               }
               this.stageWebView.addEventListener(Event.COMPLETE,this.onMobileWebViewLoaded);
               this.stageWebView.viewPort = new Rectangle(0,0,stage.stageWidth,stage.stageHeight);
               this.stageWebView.loadURL(wakeUrl);
            }
            catch(e:Error)
            {
               Out.error("WebView","wakeWebView (mobile) failed: " + e.message);
            }
         }
         else if(this.isDesktop && Boolean(this.webViewANE))
         {
            this.forceUpdateViewport();
            try
            {
               this.webViewANE.load(new URLRequest(wakeUrl));
            }
            catch(e2:Error)
            {
               Out.error("WebView","wakeWebView (desktop) failed: " + e2.message);
            }
            pTopLeft = localToGlobal(new Point(0,0));
            pBotRight = localToGlobal(new Point(960,575));
            viewW = pBotRight.x - pTopLeft.x < 1 ? stage.stageWidth : int(pBotRight.x - pTopLeft.x);
            viewH = pBotRight.y - pTopLeft.y < 1 ? stage.stageHeight : int(pBotRight.y - pTopLeft.y);
            this.webViewANE.viewPort = new Rectangle(pTopLeft.x,pTopLeft.y,viewW,viewH);
         }
      }
      
      private function runPendingWebViewJs() : void
      {
         var js:String = null;
         js = this.pendingWebViewJs;
         this.pendingWebViewJs = null;
         if(js == null)
         {
            return;
         }
         setTimeout(function():void
         {
            try
            {
               if(isDesktop && Boolean(webViewANE))
               {
                  webViewANE.callJavascriptFunction("eval",null,js);
               }
               else if(isMobile && Boolean(stageWebView))
               {
                  stageWebView.loadURL("javascript:" + js);
               }
            }
            catch(err:Error)
            {
            }
         },300);
      }
      
      private function onMobileWebViewLoaded(param1:Event) : void
      {
         if(this.stageWebView)
         {
            this.stageWebView.removeEventListener(Event.COMPLETE,this.onMobileWebViewLoaded);
         }
         this.runPendingWebViewJs();
      }
      
      private function onPropertyChange(param1:*) : void
      {
         var _loc3_:String = null;
         var _loc2_:String = null;
         if(!this.isDesktop)
         {
            return;
         }
         if(Boolean(param1.params) && param1.params.propertyName == "isLoading" && param1.params.value === false)
         {
            _loc3_ = "";
            try
            {
               _loc3_ = String(this.webViewANE.url);
            }
            catch(urlErr:*)
            {
            }
            if(_loc3_.indexOf("about:") != 0)
            {
               this.onWebViewLoadComplete(null);
            }
            return;
         }
         if(Boolean(param1.params) && param1.params.propertyName == "url")
         {
            _loc2_ = param1.params.value;
            if(Boolean(_loc2_) && _loc2_.indexOf("nsdata://") == 0)
            {
               try
               {
                  this.webViewANE.stopLoading();
               }
               catch(e:*)
               {
               }
               this.handleNsDataUrl(_loc2_);
            }
         }
      }
      
      private function updateWebViewViewport(param1:Event = null) : void
      {
         var e:Event = param1;
         if(!this.isDesktop || !this.webViewANE)
         {
            return;
         }
         setTimeout(function():void
         {
            forceUpdateViewport();
         },50);
      }
      
      private function forceUpdateViewport() : void
      {
         if(!this.isDesktop || !this.webViewANE || !stage)
         {
            return;
         }
         var _loc1_:Point = localToGlobal(new Point(0,0));
         var _loc2_:Point = localToGlobal(new Point(960,575));
         var _loc3_:int = _loc2_.x - _loc1_.x < 1 ? stage.stageWidth : int(_loc2_.x - _loc1_.x);
         var _loc4_:int = _loc2_.y - _loc1_.y < 1 ? stage.stageHeight : int(_loc2_.y - _loc1_.y);
         if(this.webViewANE.viewPort.y >= 0)
         {
            this.webViewANE.viewPort = new Rectangle(_loc1_.x,_loc1_.y,_loc3_,_loc4_);
         }
      }
      
      private function onWebViewError(param1:*) : void
      {
         if(!this.isDesktop)
         {
            return;
         }
         var _loc2_:String = "";
         if(param1.params)
         {
            if(typeof param1.params == "string")
            {
               _loc2_ = param1.params;
            }
            else if(param1.params.hasOwnProperty("url"))
            {
               _loc2_ = param1.params.url;
            }
            else if(param1.params.hasOwnProperty("failingUrl"))
            {
               _loc2_ = param1.params.failingUrl;
            }
         }
         if(Boolean(_loc2_) && _loc2_.indexOf("nsdata://") == 0)
         {
            this.handleNsDataUrl(_loc2_);
            if(this.webViewANE)
            {
               try
               {
                  this.webViewANE.goBack();
               }
               catch(e:*)
               {
               }
            }
         }
      }
      
      private function onWebViewConsole(param1:*) : void
      {
         if(!Out.enabled)
         {
            return;
         }
         try
         {
            Out.debug("WebViewConsole",JSON.stringify(param1.params));
         }
         catch(e:*)
         {
         }
      }
      
      private function onWebViewLoadComplete(param1:*) : void
      {
         Out.debug("WebView","step 9: page load complete");
         if(!this.isDesktop)
         {
            return;
         }
         var _loc2_:String = "(function() { if (window.__nsDataHook) return; window.__nsDataHook = true; document.addEventListener(\'click\', function(e) { var target = e.target; while (target && target.tagName !== \'A\') target = target.parentElement; if (target && target.href && target.href.indexOf(\'nsdata://\') === 0) { e.preventDefault(); e.stopPropagation(); onNsDataFromJS(target.href); } }, true); })();";
         try
         {
            this.webViewANE.callJavascriptFunction("eval",null,_loc2_);
         }
         catch(err:Error)
         {
         }
         this.runPendingWebViewJs();
      }
      
      private function base64Decode(param1:String) : String
      {
         var _loc2_:* = 0;
         var _loc3_:* = 0;
         var _loc4_:* = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=";
         var _loc10_:String = "";
         var _loc11_:* = 0;
         param1 = param1.replace(/[^A-Za-z0-9\+\/\=]/g,"");
         while(_loc11_ < param1.length)
         {
            _loc5_ = int(_loc9_.indexOf(param1.charAt(_loc11_++)));
            _loc6_ = int(_loc9_.indexOf(param1.charAt(_loc11_++)));
            _loc7_ = int(_loc9_.indexOf(param1.charAt(_loc11_++)));
            _loc8_ = int(_loc9_.indexOf(param1.charAt(_loc11_++)));
            _loc2_ = _loc5_ << 2 | _loc6_ >> 4;
            _loc3_ = (_loc6_ & 0x0F) << 4 | _loc7_ >> 2;
            _loc4_ = (_loc7_ & 3) << 6 | _loc8_;
            _loc10_ += String.fromCharCode(_loc2_);
            if(_loc7_ != 64)
            {
               _loc10_ += String.fromCharCode(_loc3_);
            }
            if(_loc8_ != 64)
            {
               _loc10_ += String.fromCharCode(_loc4_);
            }
         }
         return _loc10_;
      }
      
      private function proceedWithLoginAfterDelay(param1:Event) : void
      {
         this.removeEventListener(Event.ENTER_FRAME,this.proceedWithLoginAfterDelay);
         Central.main.checkFeatureControl();
         this.gotoLogin();
      }
      
      private function disposeWebView() : void
      {
         var _loc1_:Class = null;
         if(this.stageWebView)
         {
            this.stageWebView.stop();
            this.stageWebView.dispose();
            this.stageWebView = null;
         }
         if(this.isDesktop && Boolean(this.webViewANE))
         {
            try
            {
               if(stage)
               {
                  stage.removeEventListener(Event.RESIZE,this.updateWebViewViewport);
               }
               _loc1_ = getDefinitionByName("com.tuarua.WebView") as Class;
               if(_loc1_)
               {
                  _loc1_["dispose"]();
               }
               this.webViewANE = null;
            }
            catch(e:*)
            {
            }
         }
         this.freSwiftANE = null;
         this.freSharpANE = null;
      }
      
      private function applyPuffinView(param1:Event = null) : void
      {
         if(stage == null)
         {
            this.addEventListener(Event.ADDED_TO_STAGE,this.applyPuffinView);
            return;
         }
         this.removeEventListener(Event.ADDED_TO_STAGE,this.applyPuffinView);
         this.puffinViewHeight = String(this.loaderInfo.parameters.pview) == "full" ? 720 : 575;
         stage.scaleMode = StageScaleMode.NO_SCALE;
         stage.align = StageAlign.TOP_LEFT;
         this.scrollRect = new Rectangle(0,0,Data.GAME_WIDTH,this.puffinViewHeight);
         stage.addEventListener(Event.RESIZE,this.onPuffinResize);
         this.onPuffinResize();
      }
      
      private function onPuffinResize(param1:Event = null) : void
      {
         if(stage == null || stage.stageWidth < 1 || stage.stageHeight < 1)
         {
            return;
         }
         var _loc2_:Number = Math.min(stage.stageWidth / Data.GAME_WIDTH,stage.stageHeight / this.puffinViewHeight);
         this.scaleX = _loc2_;
         this.scaleY = _loc2_;
         this.x = Math.round((stage.stageWidth - Data.GAME_WIDTH * _loc2_) / 2);
         this.y = Math.round((stage.stageHeight - this.puffinViewHeight * _loc2_) / 2);
      }
      
      public function applyQuality(param1:String) : void
      {
         if(stage == null)
         {
            return;
         }
         if(param1 == "low")
         {
            stage.quality = StageQuality.LOW;
         }
         else if(param1 == "medium")
         {
            stage.quality = StageQuality.MEDIUM;
         }
         else if(param1 == "best")
         {
            stage.quality = StageQuality.BEST;
         }
         else
         {
            stage.quality = StageQuality.HIGH;
         }
      }
      
      private function initializeGame() : void
      {
         var deferred:String = null;
         var self:NinjaSaga = null;
         try
         {
            this.i = 0;
            while(this.i < Data.SECURITY_FILES.length)
            {
               this.security_filename = Data.SECURITY_FILES[this.i];
               if(this.security_filename.indexOf("/crossdomain.xml") >= 0)
               {
                  this.security_filename += "?x=" + Math.floor(Math.random() * 10000);
               }
               Security.loadPolicyFile(this.security_filename);
               ++this.i;
            }
         }
         catch(e:Error)
         {
            Out.error(this,"NS Constructor(load security files)::" + e.getStackTrace());
         }
         try
         {
            if(this.loaderInfo.parameters.client_version)
            {
               Data.BUILD_NO = this.loaderInfo.parameters.client_version;
            }
         }
         catch(e:Error)
         {
         }
         try
         {
            if(AppData.SUPPORTED_LANGUAGE.indexOf(this.loaderInfo.parameters.lang) >= 0)
            {
               AppData.lang = String(this.loaderInfo.parameters.lang);
            }
            NinjaSaga.isTestMode = true;
            AppData.lang = AppData.EN;
            if(this.isWeb)
            {
               if(this.isMinimal)
               {
                  this.applyQuality(this.isQuality);
               }
            }
            else
            {
               this.applyQuality(this.isQuality);
            }
            if(stage == null)
            {
               deferred = this.isQuality;
               self = this;
               this.addEventListener(Event.ADDED_TO_STAGE,function(param1:Event):void
               {
                  self.removeEventListener(Event.ADDED_TO_STAGE,arguments.callee as Function);
                  self.applyQuality(deferred);
               });
            }
            if(String(this.loaderInfo.parameters.puffin) == "1")
            {
               this.applyPuffinView();
            }
         }
         catch(e:Error)
         {
            Out.error(this,"NS Constructor :: Language Error");
         }
         try
         {
            this.i = 0;
            while(this.i < Data.STATIC_SERVERS.length)
            {
               if(String(this.loaderInfo.loaderURL).indexOf(Data.STATIC_SERVERS[this.i]) >= 0)
               {
                  Data.STATIC_SERVER = Data.STATIC_SERVERS[this.i];
                  break;
               }
               ++this.i;
            }
         }
         catch(e:Error)
         {
         }
         try
         {
            if(String(this.loaderInfo.loaderURL).indexOf("file://") >= 0)
            {
               StaticVariables.loadType = Data.LOAD_TYPE_LOCAL;
            }
            else
            {
               StaticVariables.loadType = Data.LOAD_TYPE_WEB;
            }
         }
         catch(e:Error)
         {
         }
         if(Data.STATIC_SERVER == null && StaticVariables.loadType == Data.LOAD_TYPE_WEB)
         {
            this.stop();
            return;
         }
         this.selfPreloadFinish(null);
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      public function setupContextMenu() : void
      {
         var _loc1_:ContextMenu = new ContextMenu();
         _loc1_.hideBuiltInItems();
         if(Data.TEST_VERSION)
         {
            _loc1_.customItems.push(new ContextMenuItem("*** Test Version ***"));
            _loc1_.customItems.push(Data.AMF_GATEWAY);
         }
         else
         {
            _loc1_.customItems.push(new ContextMenuItem("Build " + Data.BUILD_NO + "." + Data.BUILD_REVIEW));
         }
         this.contextMenu = _loc1_;
      }
      
      private function showLoading(param1:ProgressEvent) : void
      {
         var _loc2_:Number = param1.bytesLoaded / param1.bytesTotal;
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         if(_loc2_ > 1)
         {
            _loc2_ = 1;
         }
         this["preloader"].showLoadingProgress(_loc2_);
      }
      
      private function selfPreloadFinish(param1:Event) : void
      {
         Out.debug("PRELOAD"," Finish");
         var _loc2_:String = null;
         var _loc3_:Array = [];
         _loc3_.push("swf/library/code_library.swf");
         _loc3_.push("swf/library/client_library.swf");
         _loc3_.push("swf/language/" + AppData.lang + ".swf");
         _loc3_.push("swf/library/network_library.swf");
         _loc3_.push("swf/library/popup.swf");
         AppData.type = AppData.FB;
         _loc3_.push("swf/sns/facebook_connector.swf");
         if(this.loaderInfo.parameters.orkut_id)
         {
            AppData.type = AppData.OK;
            _loc3_.push("swf/sns/orkut_connector.swf");
         }
         if(this.loaderInfo.parameters.myspace_id)
         {
            AppData.type = AppData.MP;
            _loc3_.push("swf/sns/myspace_connector.swf");
         }
         if(this.loaderInfo.parameters.source)
         {
            if(this.loaderInfo.parameters.source == AppData.RR)
            {
               AppData.type = AppData.RR;
            }
            else
            {
               AppData.type = AppData.YM;
            }
         }
         var _loc4_:String = AppData.connectorPath;
         if(_loc4_)
         {
            _loc3_.push(_loc4_);
         }
         switch(AppData.lang)
         {
            case AppData.CN:
               _loc2_ = "正在初始化......";
               break;
            case AppData.ZH:
               _loc2_ = "正在初始化......";
               break;
            default:
               _loc2_ = "Initializing Game Engine...";
         }
         this["preloader"].loadSwf(_loc3_,this.preloadFinish,null,_loc2_);
      }
      
      private function preloadFinish(param1:Object) : void
      {
         Out.debug("preloadFinish","start");
         this.codeLibrary = param1["swf/library/code_library.swf"];
         this.codeLibrary.setMainMc(this);
         this.networkLibrary = param1["swf/library/network_library.swf"];
         this.networkLibrary.init();
         this.popupMc = param1["swf/library/popup.swf"];
         this["popupHolder"].addChild(this.popupMc);
         Central.main.proc.clientLib = param1["swf/library/client_library.swf"];
         Central.main.langLib = param1["swf/language/" + AppData.lang + ".swf"];
         NinjaSaga.swfObj["swf/language/" + AppData.lang + ".swf"] = param1["swf/language/" + AppData.lang + ".swf"];
         if(Boolean(this.loaderInfo) && Boolean(this.loaderInfo.parameters) && Boolean(this.loaderInfo.parameters.client_debug))
         {
            if(MD5.hash(this.loaderInfo.parameters.client_debug) == "33efb782948d3ef2b812ac77cf881ec7")
            {
               this.devTest = true;
            }
         }
         if(this.devTest == true)
         {
            this.createFPStextField();
            this["fpsTxt"].addEventListener(Event.ENTER_FRAME,this.performFrameTest);
         }
         Central.sns.fbConnector = param1["swf/sns/facebook_connector.swf"];
         if(AppData.connectorPath)
         {
            Central.sns.getInstance().setConnector(param1[AppData.connectorPath]);
         }
         Central.main.addJSCallBack();
         if(this.isWeb)
         {
            Central.sns.fbConnector.setAccessToken(this.loaderInfo.parameters.fb_at,this.sns);
            Central.main.checkFeatureControl();
            this.gotoLogin();
         }
         else
         {
            this.initWebView();
         }
      }
      
      public function onClickChooseType(param1:MouseEvent) : void
      {
         Central.main.checkFeatureControl(param1.currentTarget.AppType);
         this["buttonMC1"].visible = false;
         this["buttonMC2"].visible = false;
         this["buttonMC3"].visible = false;
         this.gotoLogin();
      }
      
      public function gotoLogin(param1:Event = null) : void
      {
         this["preloader"].hide();
         this.initSocialPlatform();
      }
      
      private function initSocialPlatform() : void
      {
         Out.debug("INIT"," SOCIAL");
         if(AppData.type == AppData.FB)
         {
            if(this.isWeb)
            {
               Out.debug("INIT"," WEB MODE");
               this.onFbLogin({
                  "uid":this.loaderInfo.parameters.fb_uid,
                  "name":this.loaderInfo.parameters.fb_name,
                  "pic_square":Central.sns.FB_GRAPH_API + this.loaderInfo.parameters.fb_uid + "&picture"
               });
            }
            else if(NinjaSaga.mobile_fb_at)
            {
               Out.debug("INIT"," APP MODE");
               this.onFbLogin({
                  "uid":NinjaSaga.mobile_fb_uid,
                  "name":NinjaSaga.mobile_fb_name,
                  "pic_square":Central.sns.FB_GRAPH_API + NinjaSaga.mobile_fb_uid + "&picture"
               });
            }
            else
            {
               Central.main.onError("0","Login Error: No params found.");
            }
            return;
         }
         if(AppData.type == AppData.OK)
         {
            this.onFbLogin({
               "uid":this.loaderInfo.parameters.orkut_id,
               "name":this.loaderInfo.parameters.orkut_name,
               "pic_square":this.loaderInfo.parameters.orkut_pic
            });
            return;
         }
         if(AppData.type == AppData.MP)
         {
            this.onFbLogin({
               "uid":this.loaderInfo.parameters.myspace_id,
               "name":this.loaderInfo.parameters.myspace_name,
               "pic_square":this.loaderInfo.parameters.orkut_pic
            });
            return;
         }
         if((AppData.type == AppData.YM || AppData.type == AppData.RR) && Boolean(this.loaderInfo.parameters.session_key))
         {
            this.login(this.loaderInfo.parameters.session_key);
            return;
         }
         this.gotoAndStop(Timeline.LOGIN);
      }
      
      public function gotoSelchar() : void
      {
         Out.debug(this,"gotoSelchar selectCharMC=" + Boolean(this.selectCharMC) + " currentLabel=" + this.currentLabel);
         if(Central.main != null)
         {
            Central.main.isOldHunting = false;
            Central.main.isNewClanWar = false;
         }
         if(Central.battle != null)
         {
            Central.battle.subType = 0;
            Central.battle.bossId = "";
         }
         this.disconnectFromMatch("gotoSelchar");
         this.gotoAndStop(Timeline.SELCHAR);
      }
      
      private function disconnectFromMatch(param1:String) : void
      {
         var s:* = undefined;
         var connected:Boolean = false;
         var reason:String = param1;
         try
         {
            s = Boolean(Central) && Boolean(Central.main) ? Central.main.socket : null;
            if(!s)
            {
               Out.debug(this,"disconnectFromMatch [" + reason + "] :: no socket");
               return;
            }
            connected = false;
            try
            {
               connected = Boolean(s.isConnected());
            }
            catch(eIC:Error)
            {
            }
            if(!connected)
            {
               Out.debug(this,"disconnectFromMatch [" + reason + "] :: socket not connected, skipping");
               return;
            }
            Out.debug(this,"disconnectFromMatch [" + reason + "] :: leaving room + logging out socket");
            try
            {
               s.leaveRoom();
            }
            catch(eLR:Error)
            {
               Out.debug(this,"disconnectFromMatch leaveRoom err: " + eLR.message);
            }
            try
            {
               s.logout();
            }
            catch(eLO:Error)
            {
               Out.debug(this,"disconnectFromMatch logout err: " + eLO.message);
            }
         }
         catch(e:Error)
         {
            Out.debug(this,"disconnectFromMatch [" + reason + "] outer err: " + e.message);
         }
      }
      
      public function gotoInit(param1:MouseEvent = null) : void
      {
         this.gotoAndStop(Timeline.INIT);
      }
      
      public function gotoMap() : void
      {
         Central.main.updateMusic();
         this.gotoAndPlay(Timeline.MAP);
      }
      
      public function gotoBattle() : void
      {
         this.gotoAndStop(Timeline.BATTLE);
      }
      
      public function gotoPanel() : void
      {
         Central.main.stopMusic();
         this.gotoAndStop(Timeline.PANEL);
      }
      
      public function gotoMCPlayer() : void
      {
         this.gotoAndStop(Timeline.MC_PLAYER);
      }
      
      public function gotoEngage() : void
      {
         this.gotoAndStop(Timeline.ENGAGE);
      }
      
      public function gotoMapMission(param1:Event = null) : void
      {
         this.gotoAndStop(Timeline.MAP_MISSION);
      }
      
      private function onPreloader() : void
      {
         this.stop();
      }
      
      private function onLogin() : void
      {
      }
      
      private function onSelchar() : void
      {
         if(AppData.type != AppData.RR)
         {
            this["rr_selectCharMC"].visible = false;
         }
         else
         {
            this["selectCharMC"].visible = false;
         }
         this.stop();
      }
      
      private function onInit() : void
      {
         if(this.isWeb)
         {
            try
            {
               ExternalInterface.call("console.log","onInit");
            }
            catch(e:*)
            {
            }
         }
         this.stop();
         Central.main.preloadData();
      }
      
      private function onMap() : void
      {
         Central.main.callGoogleAnalytics("Login","OnMap",Central.main.getMainChar().getDBChar().character_id);
         this.stop();
         this["mapHolder"].addChild(this.mapMc);
         this["menuHolder"].addChild(this.mapMenuMc);
         Central.main.onEnterMap();
      }
      
      public function onShowAdminMessage() : void
      {
         this["popupAdminMessage"]["text"].text = Central.main.adminMessage;
      }
      
      private function onBattle() : void
      {
         this.stop();
         this["menuHolder"].addChild(this.mapMenuMc);
         this["tutorialHintMc"].visible = false;
      }
      
      private function onPanel() : void
      {
         this.stop();
         Central.main.showPanel();
      }
      
      private function onMCPlayer() : void
      {
         this.stop();
         this["mcHolder"].addChild(Central.main.cinematicsMc);
      }
      
      private function onEngage() : void
      {
         this.stop();
         if(Central.main.MISSION_ENGAGE_RESET == true || Central.main.MISSION_ENGAGE_RESET == null)
         {
            this.engageMc = null;
            GF.removeAllChild(this["engageHolder"]);
            Central.main.MISSION_ENGAGE_RESET = false;
         }
         if(Central.main.MISSION_ENGAGE_BG == null || Central.main.MISSION_ENGAGE_BG == "")
         {
            Central.main.MISSION_ENGAGE_BG = MissionData.ENGAGE_BG;
         }
         if(this.engageMc == null)
         {
            Central.main.loadSwf(["swf/library/" + Central.main.MISSION_ENGAGE_BG + ".swf"],this.loadEngageFinish);
         }
         else
         {
            this["engageHolder"].addChild(this.engageMc);
            this.engageMc.show();
         }
      }
      
      private function onMapMission() : void
      {
         this.stop();
      }
      
      public function showError() : void
      {
         var _loc1_:* = "";
         var _loc2_:String = "";
         if(int(Central.main.errorCode) > 0)
         {
            _loc1_ = "(Error " + Central.main.errorCode + ")";
         }
         if(Central.main.errorCode == "1100" || Central.main.errorMessage != null && String(Central.main.errorMessage) != "")
         {
            _loc2_ = Central.main.errorMessage;
         }
         else
         {
            _loc2_ = Central.main.errorData.getErrorString(Central.main.errorCode);
         }
         if(Central.main.errorCode == "2000")
         {
            MovieClip(this.parent)["errorMc"].show2000(_loc1_,_loc2_);
         }
         else
         {
            MovieClip(this.parent)["errorMc"].show(_loc1_,_loc2_);
         }
         this.stop();
         Mixer.getInstance().muteAll();
      }
      
      private function loadEngageFinish(param1:Object) : void
      {
         if(Central.main.MISSION_ENGAGE_BG == null || Central.main.MISSION_ENGAGE_BG == "")
         {
            Central.main.MISSION_ENGAGE_BG = MissionData.ENGAGE_BG;
         }
         this.engageMc = param1["swf/library/" + Central.main.MISSION_ENGAGE_BG + ".swf"];
         this.onEngage();
      }
      
      private function onFBConnect(param1:String) : void
      {
         Out.debug(this,"sns connected, initializing login info...");
         Central.sns.fbConnector.conn.initData(this.onFbLogin);
      }
      
      private function onFbLogin(param1:Object) : void
      {
         Out.debug(this,"got login info... " + param1 + " :: loggin in...");
         if(param1)
         {
            FBUser.uid = param1.uid;
            FBUser.username = param1.name;
            if(param1.pic_square)
            {
               FBUser.pic = param1.pic_square;
            }
            Out.debug(this,"LOGIN STEP 1 :: dispatching SystemService.requireLogin uid=" + FBUser.uid + " time=" + this.loaderInfo.parameters.time);
            Central.main.amfClient.service("SystemService.requireLogin",[this.loaderInfo.parameters.time,this.loaderInfo.parameters.hash_time,FBUser.uid],this.requireLoginResponse);
            Central.main.callJS("validateDomain");
            this.validTimer = new Timer(8000,1);
            this.validTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
            this.validTimer.start();
         }
         else
         {
            Central.main.onError("0","Oops! Sorry, there is an error connecting to Facebook server. Please refresh this page or try again later.");
         }
      }
      
      private function onTimerComplete(param1:TimerEvent) : void
      {
         if(this.loginCompleted)
         {
            this.validTimer.reset();
            this.validTimer.stop();
            this.validTimer = null;
            return;
         }
         Out.error(this,"LOGIN TIMEOUT :: 8s validTimer fired and login did NOT reach STEP 4 (snsLogin response)");
         this.validTimer.reset();
         this.validTimer.stop();
         this.validTimer = null;
      }
      
      private function requireLoginResponse(param1:Object) : void
      {
         Out.debug(this,"LOGIN STEP 2 :: requireLoginResponse entry, response=" + (param1 ? "present" : "null") + " status=" + (param1 ? param1.status : "?") + " error=" + (param1 ? param1.error : "?"));
         if(!Central.main.validateAmfResponse(param1))
         {
            Out.error(this,"LOGIN STEP 2 :: requireLoginResponse FAILED validateAmfResponse, aborting");
            return;
         }
         var _loc2_:String = param1.result;
         var _loc3_:String = _loc2_ + String(FBUser.uid) + AppData.type + String(Data.BUILD_NO) + this.codeLibrary.codec;
         var _loc4_:String = Central.main.getLoginHash(_loc2_,_loc3_);
         if(this.isWeb)
         {
            Central.main.ACCESS_TOKEN = this.loaderInfo.parameters.fb_at;
            Out.debug(this,"LOGIN STEP 3a :: dispatching SystemService.snsLogin (web) lang=" + AppData.lang);
            Central.main.amfClient.service("SystemService.snsLogin",[FBUser.uid,AppData.type,Data.BUILD_NO,_loc2_,_loc4_,this.loaderInfo.parameters.fb_sig,this.loaderInfo.parameters.fb_at,AppData.lang],this.onAmfLoginResult);
         }
         else if(NinjaSaga.mobile_fb_uid)
         {
            Central.main.ACCESS_TOKEN = NinjaSaga.mobile_fb_at;
            Out.debug(this,"LOGIN STEP 3b :: dispatching SystemService.snsLogin (mobile) lang=" + AppData.lang);
            Central.main.amfClient.service("SystemService.snsLogin",[FBUser.uid,AppData.type,Data.BUILD_NO,_loc2_,_loc4_,NinjaSaga.mobile_fb_sig,NinjaSaga.mobile_fb_at,AppData.lang],this.onAmfLoginResult);
         }
         else
         {
            Out.error(this,"LOGIN STEP 3 :: NEITHER isWeb NOR mobile_fb_uid set, snsLogin NOT dispatched (stuck here)");
         }
      }
      
      private function login(param1:String) : void
      {
         var _loc2_:String = "" + String(param1) + AppData.type + String(Data.BUILD_NO) + this.codeLibrary.codec;
         var _loc3_:String = Central.main.getLoginHash("",_loc2_);
         switch(AppData.type)
         {
            case AppData.RR:
               Central.main.amfClient.service("SystemService.snsLogin",[param1,Data.BUILD_NO],this.onAmfLoginResult);
               break;
            default:
               Central.main.amfClient.service("SystemService.snsLogin",[param1,AppData.type,Data.BUILD_NO,"",_loc3_,AppData.lang],this.onAmfLoginResult);
         }
      }
      
      private function onAmfLoginResult(param1:Object) : void
      {
         var _loc3_:Array;
         var _loc4_:String;
         var _loc5_:Object;
         var _loc2_:Array = null;
         Out.debug(this,"LOGIN STEP 4 :: onAmfLoginResult entry, response=" + (param1 ? "present" : "null") + " status=" + (param1 ? param1.status : "?") + " error=" + (param1 ? param1.error : "?"));
         this.loginCompleted = true;
         if(!Central.main.validateAmfResponse(param1))
         {
            Out.error(this,"LOGIN STEP 4 :: onAmfLoginResult FAILED validateAmfResponse, aborting");
            return;
         }
         _loc3_ = param1.result as Array;
         _loc4_ = param1.signature;
         Central.main.country_area = param1.country_area;
         Central.main.isNewAccount = param1.isNewAccount;
         Central.main.promoteId = param1.promote_id;
         if(param1.isTrialEmblem == 1)
         {
            Central.main.isTrailEmblem = true;
            if(param1.isExpired == 1)
            {
               Central.main.isExpired = true;
            }
         }
         _loc5_ = param1.account_lock as Object;
         if(_loc5_ != null)
         {
            Central.main.paymentStatus = _loc5_.status;
            Central.main.paymentTitle = _loc5_.title;
            Central.main.paymentText = _loc5_.reason;
            Central.main.showLearnMoreBtn = _loc5_.showLearnMoreBtn;
            if(AppData.lang == AppData.ZH)
            {
               Central.main.showNewLockPopup = Central.main.paymentTitle == "賬單出現問題" ? true : false;
            }
            else
            {
               Central.main.showNewLockPopup = Central.main.paymentTitle == "New Payment Cancelled" ? true : false;
            }
            if(Central.main.paymentTitle.toLocaleLowerCase().indexOf("title:") == 0)
            {
               Central.main.paymentTitle = Central.main.paymentTitle.substring(6);
            }
            else
            {
               if(String(Central.main.paymentText).length <= 0)
               {
                  Central.main.paymentText = Central.main.langLib.get(953);
               }
               if(Central.main.paymentText.toLocaleLowerCase().indexOf("hack") >= 0)
               {
                  Central.main.paymentTitle = Central.main.langLib.get(1724)[3];
               }
               else
               {
                  Central.main.paymentTitle = Central.main.langLib.get(1724)[2];
               }
            }
         }
         else
         {
            Central.main.paymentStatus = false;
         }
         if(AppData.type == AppData.RR)
         {
            Central.main.RR_SESSION_KEY = this.loaderInfo.parameters.rr_session_key;
            Central.main.ACCESS_TOKEN = Central.main.RR_SESSION_KEY;
         }
         if(Account.setupAccount(_loc3_,_loc4_))
         {
            Central.main.dataParser.parseVersionData(param1.swf_versions);
            _loc2_ = [];
            _loc2_.push({
               "path":"swf/language/data_library_" + AppData.lang + ".swf",
               "version":AppData.dataVer
            });
            this["preloader"].loadSwfByVersion(_loc2_,this.loadDataFinish,null,Central.main.langLib.get(314));
            Central.main.accRegTutStatus = param1.account_registered_tutored;
            Central.main.accRegActiveStatus = param1.account_registered_password;
            if(Boolean(this.selectCharMC))
            {
               try
               {
                  Out.debug(this,"onAmfLoginResult -> selectCharMC.refresh() (new session)");
                  this.selectCharMC.refresh();
               }
               catch(e:Error)
               {
                  Out.debug(this,"onAmfLoginResult refresh err: " + e);
               }
            }
         }
         else
         {
            Central.main.showInfo(Central.main.langLib.get(310));
         }
      }
      
      private function loadDataFinish(param1:Object) : void
      {
         Central.main.dataLib = param1["swf/language/data_library_" + AppData.lang + ".swf"];
         Central.main.checkAmf();
      }
      
      public function getAsset(param1:String) : *
      {
         if(param1 == "ninjasaga.linkage.PaymentStatus")
         {
            return new PaymentStatus();
         }
         var _loc2_:Class = Class(getDefinitionByName(param1));
         return new _loc2_();
      }
      
      private function createFPStextField() : void
      {
         this.fpsTxt.width = 76;
         this.fpsTxt.height = 32;
         this.fpsTxt.x = 960 - this.fpsTxt.width - 2;
         this.fpsTxt.y = 780 - this.fpsTxt.height - 2;
         this.fpsTxt.name = "fpsTxt";
         this.fpsTxt.text = "";
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.bold = false;
         _loc1_.size = 24;
         _loc1_.color = 16711680;
         _loc1_.align = TextFormatAlign.LEFT;
         _loc1_.font = "Arial";
         this.fpsTxt.defaultTextFormat = _loc1_;
         this.addChild(this.fpsTxt);
      }
      
      private function performFrameTest(param1:Event) : void
      {
         this.frames += 1;
         this.curTimer = getTimer();
         if(this.curTimer - this.prevTimer >= 1000)
         {
            this["fpsTxt"].text = String("fps:" + this.frames);
            this.prevTimer = this.curTimer;
            this.frames = 0;
         }
      }
      
      internal function frame1() : *
      {
         this.onPreloader();
      }
      
      internal function frame6() : *
      {
         this.onLogin();
      }
      
      internal function frame11() : *
      {
         this.onSelchar();
      }
      
      internal function frame16() : *
      {
         this.onInit();
      }
      
      internal function frame22() : *
      {
         stop();
         this.onMap();
      }
      
      internal function frame26() : *
      {
         this.onBattle();
      }
      
      internal function frame31() : *
      {
         this.onPanel();
      }
      
      internal function frame36() : *
      {
         this.onEngage();
      }
      
      internal function frame41() : *
      {
         this.onMapMission();
      }
      
      internal function frame46() : *
      {
         this.onMCPlayer();
      }
      
      internal function frame51() : *
      {
         stop();
      }
      
      internal function frame56() : *
      {
         this.stop();
      }
   }
}

