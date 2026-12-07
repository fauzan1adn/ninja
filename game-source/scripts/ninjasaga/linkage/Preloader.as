package ninjasaga.linkage
{
   import br.com.stimuli.loading.BulkErrorEvent;
   import br.com.stimuli.loading.BulkLoader;
   import br.com.stimuli.loading.BulkProgressEvent;
   import br.com.stimuli.loading.loadingtypes.LoadingItem;
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.HTTPStatusEvent;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;
   import ninjasaga.data.Data;
   import ninjasaga.data.StaticVariables;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2061")]
   public class Preloader extends MovieClip
   {
      
      private static const STALL_NO_OPEN_MS:int = 10000;
      
      private static const STALL_STREAM_MS:int = 8000;
      
      private static const MAX_FORCE_RETRIES:int = 2;
      
      public var preloaderMC:MovieClip;
      
      private var byVersion:Boolean = false;
      
      private var loadSwfArr:Array = null;
      
      private var onCompleteFn:Function;
      
      private var completeParams:Object;
      
      private var _displayText:String;
      
      private var _tipDisplayText:String;
      
      private var loader:BulkLoader;
      
      private var loadingShown:Boolean = false;
      
      private var loadedUrls:Array = null;
      
      private var _busy:Boolean = false;
      
      private var _loadQueue:Array = [];
      
      private var preloader_runs:* = 0;
      
      private var _batchStartTime:int = 0;
      
      private var _watchdog:Timer = null;
      
      private var _pendingItems:Array = null;
      
      private var _itemProgress:Object = null;
      
      private var _itemRetries:Object = null;
      
      public function Preloader()
      {
         addFrameScript(0,this.frame1,9,this.frame10);
         super();
      }
      
      public function show() : void
      {
         this.gotoAndStop(Timeline.SHOW);
      }
      
      public function hide() : void
      {
         this.loadingShown = false;
         this.gotoAndStop(Timeline.IDLE);
      }
      
      public function get isLoading() : Boolean
      {
         if(this.currentLabel == Timeline.IDLE)
         {
            return false;
         }
         return true;
      }
      
      public function onShow() : void
      {
         this.stop();
         if(Boolean(Central.main) && Central.main.preloader_status == 1)
         {
            this["preloaderMC"].gotoAndPlay("old_mc");
         }
         else
         {
            this["preloaderMC"].gotoAndPlay("new_mc");
         }
      }
      
      public function updateMc() : void
      {
         var _loc3_:Object = null;
         var _loc4_:LoadingItem = null;
         var _loc1_:uint = 0;
         var _loc2_:String = null;
         this.loadingShown = true;
         ++this.preloader_runs;
         if(this.preloader_runs > 2)
         {
            this["preloaderMC"]["loadingIcon"].scaleX = 0.75;
            this["preloaderMC"]["loadingIcon"].scaleY = 0.75;
            this["preloaderMC"]["loadingIcon"].x += 40;
            this["preloaderMC"]["loadingIcon"].y -= 50;
            this["preloaderMC"]["statusTxt"].x -= 10;
            this["preloaderMC"]["statusTxt"].y -= 120;
            this["preloaderMC"]["percentTxt"].x -= 10;
            this["preloaderMC"]["percentTxt"].y -= 120;
            this["preloaderMC"]["percentIcon"].x -= 10;
            this["preloaderMC"]["percentIcon"].y -= 120;
         }
         if(this["preloaderMC"]["percentTxt"])
         {
            this["preloaderMC"]["percentTxt"].text = "0";
         }
         if(this["preloaderMC"]["loadingIcon"]["loadingBar"])
         {
            this["preloaderMC"]["loadingIcon"]["loadingBar"].gotoAndStop(1);
         }
         if(Central.main)
         {
            switch(AppData.lang)
            {
               case AppData.CN:
                  this["preloaderMC"]["statusTxt"].text = "载入中......";
                  break;
               case AppData.ZH:
                  this["preloaderMC"]["statusTxt"].text = "載入中......";
                  break;
               default:
                  this["preloaderMC"]["statusTxt"].text = "Loading...";
            }
         }
         else
         {
            switch(AppData.lang)
            {
               case AppData.CN:
                  this["preloaderMC"]["statusTxt"].text = "载入中......";
                  break;
               case AppData.ZH:
                  this["preloaderMC"]["statusTxt"].text = "載入中......";
                  break;
               default:
                  this["preloaderMC"]["statusTxt"].text = "Loading...";
            }
         }
         if(this._displayText)
         {
            this["preloaderMC"]["statusTxt"].text = this._displayText;
         }
         if(this.loadSwfArr != null)
         {
            if(this.loadSwfArr.length == 0)
            {
               this.onLoadFinish(null);
               return;
            }
            this.loader = BulkLoader.createUniqueNamedLoader();
            this.loadedUrls = [];
            this._pendingItems = [];
            this._itemProgress = {};
            this._itemRetries = {};
            this._batchStartTime = getTimer();
            Out.debug(this,"BATCH START :: " + this.loadSwfArr.length + " files");
            _loc1_ = 0;
            while(_loc1_ < this.loadSwfArr.length)
            {
               if(this.byVersion)
               {
                  if(StaticVariables.loadType == Data.LOAD_TYPE_LOCAL || String(this.loadSwfArr[_loc1_].path).indexOf("http://") >= 0)
                  {
                     _loc2_ = Data.STATIC_SERVER + "swf/" + this.loadSwfArr[_loc1_].version + "/" + this.loadSwfArr[_loc1_].path;
                  }
                  else
                  {
                     _loc2_ = Data.STATIC_SERVER + "swf/" + this.loadSwfArr[_loc1_].version + "/" + this.loadSwfArr[_loc1_].path;
                  }
               }
               else if(StaticVariables.loadType == Data.LOAD_TYPE_LOCAL || String(this.loadSwfArr[_loc1_]).indexOf("http://") >= 0)
               {
                  _loc2_ = this.loadSwfArr[_loc1_];
               }
               else
               {
                  _loc2_ = Data.STATIC_SERVER + "swf/" + Data.BUILD_NO + "/" + this.loadSwfArr[_loc1_];
               }
               if(Data.CACHE_BUST)
               {
                  if(_loc2_.indexOf("?") >= 0)
                  {
                     _loc2_ += "&_t=" + new Date().getTime();
                  }
                  else
                  {
                     _loc2_ += "?_t=" + new Date().getTime();
                  }
               }
               Out.debug("Load: ",_loc2_);
               this.loadedUrls.push(_loc2_);
               _loc3_ = {};
               _loc3_[BulkLoader.MAX_TRIES] = 3;
               _loc4_ = this.loader.add(_loc2_,_loc3_);
               if(_loc4_)
               {
                  this._pendingItems.push(_loc4_);
                  this._itemRetries[_loc4_.url ? _loc4_.url.url : _loc2_] = 0;
                  _loc4_.addEventListener(Event.OPEN,this.onItemOpen,false,0,true);
                  _loc4_.addEventListener(HTTPStatusEvent.HTTP_STATUS,this.onItemHttpStatus,false,0,true);
                  _loc4_.addEventListener(Event.COMPLETE,this.onItemComplete,false,0,true);
                  _loc4_.addEventListener(BulkLoader.ERROR,this.onItemError,false,0,true);
               }
               _loc1_++;
            }
            this.loader.addEventListener(BulkLoader.COMPLETE,this.onLoadFinish);
            this.loader.addEventListener(BulkLoader.PROGRESS,this.onLoadProgress);
            this.loader.addEventListener(BulkLoader.ERROR,this.onLoadError);
            if(this._watchdog)
            {
               this._watchdog.stop();
               this._watchdog.removeEventListener(TimerEvent.TIMER,this.onWatchdog);
            }
            this._watchdog = new Timer(5000);
            this._watchdog.addEventListener(TimerEvent.TIMER,this.onWatchdog);
            this._watchdog.start();
            this.loader.start(24);
         }
      }
      
      public function onIdle() : void
      {
      }
      
      private function shortUrl(param1:String) : String
      {
         if(!param1)
         {
            return "<null>";
         }
         var _loc2_:int = param1.indexOf("?");
         var _loc3_:String = _loc2_ >= 0 ? param1.substr(0,_loc2_) : param1;
         var _loc4_:int = _loc3_.lastIndexOf("/");
         return _loc4_ >= 0 ? _loc3_.substr(_loc4_ + 1) : _loc3_;
      }
      
      private function onItemOpen(param1:Event) : void
      {
         var _loc2_:LoadingItem = param1.currentTarget as LoadingItem;
         if(!_loc2_)
         {
            return;
         }
         var _loc3_:String = _loc2_.url ? _loc2_.url.url : null;
         if(Boolean(_loc3_) && Boolean(this._itemProgress))
         {
            this._itemProgress[_loc3_] = {
               "bytes":0,
               "time":getTimer()
            };
         }
         Out.debug(this,"ITEM OPEN [" + (getTimer() - this._batchStartTime) + "ms] " + this.shortUrl(_loc3_));
      }
      
      private function onItemHttpStatus(param1:HTTPStatusEvent) : void
      {
         var _loc2_:LoadingItem = param1.currentTarget as LoadingItem;
         if(!_loc2_)
         {
            return;
         }
         Out.debug(this,"ITEM HTTP " + param1.status + " [" + (getTimer() - this._batchStartTime) + "ms] " + this.shortUrl(_loc2_.url ? _loc2_.url.url : null));
      }
      
      private function onItemComplete(param1:Event) : void
      {
         var _loc2_:LoadingItem = param1.currentTarget as LoadingItem;
         if(!_loc2_)
         {
            return;
         }
         var _loc3_:int = this._pendingItems ? this._pendingItems.indexOf(_loc2_) : -1;
         if(_loc3_ >= 0)
         {
            this._pendingItems.splice(_loc3_,1);
         }
         var _loc4_:Number = _loc2_.timeToDownload > 0 ? _loc2_.bytesTotal / 1024 / (_loc2_.timeToDownload / 1000) : 0;
         Out.debug(this,"ITEM DONE [" + (getTimer() - this._batchStartTime) + "ms] latency=" + Math.round(_loc2_.latency * 1000) + "ms download=" + _loc2_.timeToDownload + "ms size=" + _loc2_.bytesTotal + "B speed=" + Math.round(_loc4_) + "KB/s " + this.shortUrl(_loc2_.url ? _loc2_.url.url : null));
      }
      
      private function onItemError(param1:Event) : void
      {
         var _loc2_:LoadingItem = param1.currentTarget as LoadingItem;
         if(!_loc2_)
         {
            return;
         }
         Out.error(this,"ITEM ERROR [" + (getTimer() - this._batchStartTime) + "ms] httpStatus=" + _loc2_.httpStatus + " " + this.shortUrl(_loc2_.url ? _loc2_.url.url : null));
      }
      
      private function onWatchdog(param1:TimerEvent) : void
      {
         var _now_:int;
         var _toRetry_:Array;
         var _i_:int;
         var _r_:int;
         var _li_:LoadingItem = null;
         var _key_:String = null;
         var _pct_:int = 0;
         var _stallReason_:String = null;
         var _track_:Object = null;
         var _tries_:int = 0;
         var _ri_:LoadingItem = null;
         var _rkey_:String = null;
         var _elapsed_:int = getTimer() - this._batchStartTime;
         if(!this._pendingItems || this._pendingItems.length == 0)
         {
            return;
         }
         Out.debug(this,"WATCHDOG [" + _elapsed_ + "ms] " + this._pendingItems.length + " files still pending:");
         _now_ = getTimer();
         _toRetry_ = [];
         _i_ = 0;
         while(_i_ < this._pendingItems.length)
         {
            _li_ = this._pendingItems[_i_] as LoadingItem;
            if(_li_)
            {
               _key_ = _li_.url ? _li_.url.url : null;
               _pct_ = _li_.bytesTotal > 0 ? int(Math.floor(100 * _li_.bytesLoaded / _li_.bytesTotal)) : 0;
               _stallReason_ = null;
               if(_li_.status == LoadingItem.STATUS_STARTED)
               {
                  _track_ = _key_ ? this._itemProgress[_key_] : null;
                  if(_track_)
                  {
                     if(_li_.bytesLoaded > _track_.bytes)
                     {
                        _track_.bytes = _li_.bytesLoaded;
                        _track_.time = _now_;
                     }
                     else if(_now_ - _track_.time > STALL_STREAM_MS)
                     {
                        _stallReason_ = "stream-stall " + (_now_ - _track_.time) + "ms no bytes";
                     }
                  }
               }
               else if(_li_.status == null || _li_.status == LoadingItem.STATUS_STOPPED)
               {
                  if(_elapsed_ > STALL_NO_OPEN_MS)
                  {
                     _stallReason_ = "no-open " + _elapsed_ + "ms in queue";
                  }
               }
               Out.debug(this,"  PENDING status=" + _li_.status + " " + _li_.bytesLoaded + "/" + _li_.bytesTotal + "B (" + _pct_ + "%) http=" + _li_.httpStatus + (_stallReason_ ? " STALL=" + _stallReason_ : "") + " " + this.shortUrl(_key_));
               if(Boolean(_stallReason_) && Boolean(_key_))
               {
                  _tries_ = int(this._itemRetries[_key_]);
                  if(_tries_ < MAX_FORCE_RETRIES)
                  {
                     this._itemRetries[_key_] = _tries_ + 1;
                     _toRetry_.push(_li_);
                  }
                  else
                  {
                     Out.error(this,"  GIVE UP retries=" + _tries_ + " " + this.shortUrl(_key_));
                  }
               }
            }
            _i_++;
         }
         _r_ = 0;
         while(_r_ < _toRetry_.length)
         {
            _ri_ = _toRetry_[_r_] as LoadingItem;
            _rkey_ = _ri_.url ? _ri_.url.url : null;
            Out.debug(this,"  FORCE RETRY (" + this._itemRetries[_rkey_] + "/" + MAX_FORCE_RETRIES + ") " + this.shortUrl(_rkey_));
            try
            {
               this.loader.pause(_ri_,true);
               if(Boolean(_rkey_) && Boolean(this._itemProgress))
               {
                  this._itemProgress[_rkey_] = {
                     "bytes":0,
                     "time":getTimer()
                  };
               }
               this.loader.resume(_ri_);
            }
            catch(e:Error)
            {
               Out.error(this,"  FORCE RETRY failed: " + e.message);
            }
            _r_++;
         }
      }
      
      private function stopWatchdog() : void
      {
         if(this._watchdog)
         {
            this._watchdog.stop();
            this._watchdog.removeEventListener(TimerEvent.TIMER,this.onWatchdog);
            this._watchdog = null;
         }
      }
      
      private function releaseLoader() : void
      {
         if(this.loader != null)
         {
            this.loader.removeEventListener(BulkLoader.COMPLETE,this.onLoadFinish);
            this.loader.removeEventListener(BulkLoader.PROGRESS,this.onLoadProgress);
            this.loader.removeEventListener(BulkLoader.ERROR,this.onLoadError);
            this.loader.clear();
            this.loader = null;
         }
      }
      
      private function onLoadFinish(param1:Event) : void
      {
         var _loc9_:String = null;
         this.stopWatchdog();
         Out.debug(this,"BATCH FINISH [" + (getTimer() - this._batchStartTime) + "ms] all files loaded");
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:Object = new Object();
         var _loc6_:Object = new Object();
         var _loc7_:Array = [];
         var _loc8_:uint = 0;
         while(_loc8_ < this.loadSwfArr.length)
         {
            _loc2_ = this.byVersion ? this.loadSwfArr[_loc8_].path : this.loadSwfArr[_loc8_];
            _loc9_ = Boolean(this.loadedUrls) && _loc8_ < this.loadedUrls.length ? this.loadedUrls[_loc8_] : _loc2_;
            _loc5_[_loc2_] = this.loader.getMovieClip(_loc9_);
            if(!_loc5_[_loc2_])
            {
               Out.error(this,"onLoadFinish :: no movieclip for " + _loc9_);
               _loc8_++;
            }
            else
            {
               _loc3_ = _loc5_[_loc2_].loaderInfo.url;
               _loc7_.push([_loc3_,_loc5_[_loc2_].loaderInfo.bytesTotal,_loc5_[_loc2_].loaderInfo.bytesLoaded,_loc5_[_loc2_].loaderInfo.sameDomain,_loc5_[_loc2_].loaderInfo.swfVersion,_loc5_[_loc2_].loaderInfo.actionScriptVersion,_loc5_[_loc2_].loaderInfo.parameters]);
               _loc8_++;
            }
         }
         this.releaseLoader();
         this.loadSwfArr = null;
         this.hide();
         this._busy = false;
         if(Out.enabled)
         {
            trace("rockman>>>>>>>>>>>>>>>>>onloadfinish swfObj = " + GF.printObject(_loc5_));
         }
         if(this.completeParams == null)
         {
            this.onCompleteFn(_loc5_);
         }
         else
         {
            this.onCompleteFn(_loc5_,this.completeParams);
         }
         this.startNextLoad();
         if(Central.main.isNewChar)
         {
            return;
         }
         trace("rockman>>>>>>>>>>>>>>>>>onloadfinish before fileCheck check.");
         if(Central.main != null)
         {
            if("fileCheck" in Central.main)
            {
               trace("rockman>>>>>>>>>>>>>>>>>onloadfinish fileCheck found");
               Central.main.fileCheck(_loc7_);
            }
            else
            {
               trace("rockman>>>>>>>>>>>>>>>>>onloadfinish fileCheck NOT found");
               Central.main.onError("302");
            }
         }
      }
      
      private function onLoadProgress(param1:BulkProgressEvent) : void
      {
         var _loc2_:Number = param1.percentLoaded;
         if(_loc2_ > 0)
         {
            this.showLoadingProgress(_loc2_);
         }
      }
      
      private function onLoadError(param1:BulkErrorEvent) : void
      {
         var _loc2_:*;
         var errs:Array;
         this.stopWatchdog();
         this.releaseLoader();
         _loc2_ = undefined;
         errs = Boolean(param1) && Boolean(param1.errors) ? param1.errors : [];
         for each(_loc2_ in errs)
         {
            Out.error(this," BulkLoader :: " + _loc2_ + " has failed to load.");
            try
            {
               if(Central.main)
               {
                  Central.main.onError("0","Some files failed to load. Please reload the game.");
               }
               else
               {
                  Out.error(this,"Central.main is null at preload error time");
               }
            }
            catch(e:Error)
            {
               Out.error(this,"onLoadError onError dispatch failed: " + e.message);
            }
         }
         this.hide();
         this._busy = false;
         this.startNextLoad();
      }
      
      public function loadSwf(param1:Array, param2:Function, param3:Object, param4:String = null) : void
      {
         this.enqueueLoad(false,param1,param2,param3,param4);
      }
      
      public function loadSwfByVersion(param1:Array, param2:Function, param3:Object, param4:String = null) : void
      {
         this.enqueueLoad(true,param1,param2,param3,param4);
      }
      
      private function enqueueLoad(param1:Boolean, param2:Array, param3:Function, param4:Object, param5:String) : void
      {
         this._loadQueue.push({
            "byVersion":param1,
            "arr":param2,
            "fn":param3,
            "params":param4,
            "text":param5
         });
         this.startNextLoad();
      }
      
      private function startNextLoad() : void
      {
         if(this._busy)
         {
            return;
         }
         if(this._loadQueue == null || this._loadQueue.length == 0)
         {
            return;
         }
         var _loc1_:Object = this._loadQueue.shift();
         this._busy = true;
         this.byVersion = _loc1_.byVersion;
         this.loadSwfArr = _loc1_.arr;
         this.onCompleteFn = _loc1_.fn;
         this.completeParams = _loc1_.params;
         this._displayText = _loc1_.text;
         this.show();
      }
      
      public function set displayText(param1:String) : void
      {
         this["preloaderMC"]["statusTxt"].text = param1;
      }
      
      public function showLoadingProgress(param1:Number) : void
      {
         var _loc2_:int = 0;
         if(this.loadingShown)
         {
            _loc2_ = Math.ceil(param1 * 100);
            this["preloaderMC"]["percentTxt"].text = String(_loc2_);
            if(_loc2_ == 0)
            {
               this["preloaderMC"]["loadingIcon"]["loadingBar"].gotoAndStop(1);
            }
            else
            {
               this["preloaderMC"]["loadingIcon"]["loadingBar"].gotoAndStop(_loc2_);
            }
         }
      }
      
      public function dynamicLoad(param1:String, param2:Function) : void
      {
         if(!(StaticVariables.loadType == Data.LOAD_TYPE_LOCAL || String(param1).indexOf("http://") >= 0 || String(param1).indexOf("https://") >= 0))
         {
            param1 = Data.STATIC_SERVER + "swf/" + Data.BUILD_NO + "/" + param1;
         }
         if(Data.CACHE_BUST)
         {
            if(param1.indexOf("?") >= 0)
            {
               param1 += "&_t=" + new Date().getTime();
            }
            else
            {
               param1 += "?_t=" + new Date().getTime();
            }
         }
         new OneTimeLoader(param1,param2);
      }
      
      internal function frame1() : *
      {
         this.onShow();
      }
      
      internal function frame10() : *
      {
         this.onIdle();
      }
   }
}

import br.com.stimuli.loading.BulkErrorEvent;
import br.com.stimuli.loading.BulkLoader;
import br.com.stimuli.loading.BulkProgressEvent;
import com.utils.Out;
import flash.display.MovieClip;
import flash.events.Event;

class OneTimeLoader
{
   
   private var path:String;
   
   private var callback:Function;
   
   private var loader:BulkLoader;
   
   public function OneTimeLoader(param1:String, param2:Function)
   {
      super();
      this.path = param1;
      this.callback = param2;
      this.loader = BulkLoader.createUniqueNamedLoader();
      this.loader.add(this.path);
      this.loader.addEventListener(BulkLoader.COMPLETE,this.onLoadFinish);
      this.loader.addEventListener(BulkLoader.PROGRESS,this.onLoadProgress);
      this.loader.addEventListener(BulkLoader.ERROR,this.onLoadError);
      this.loader.start();
   }
   
   private function onLoadFinish(param1:Event) : void
   {
      var _loc2_:MovieClip = this.loader.getMovieClip(this.path);
      this.releaseLoader();
      this.callback(_loc2_);
   }
   
   private function releaseLoader() : void
   {
      if(this.loader != null)
      {
         this.loader.removeEventListener(BulkLoader.COMPLETE,this.onLoadFinish);
         this.loader.removeEventListener(BulkLoader.PROGRESS,this.onLoadProgress);
         this.loader.removeEventListener(BulkLoader.ERROR,this.onLoadError);
         this.loader.clear();
         this.loader = null;
      }
   }
   
   private function onLoadProgress(param1:BulkProgressEvent) : void
   {
   }
   
   private function onLoadError(param1:BulkErrorEvent) : void
   {
      var _loc2_:* = undefined;
      for each(_loc2_ in param1.errors)
      {
         Out.error(this,"BulkLoader :: OneTimeLoader :: " + _loc2_ + " has failed to load.");
      }
      this.releaseLoader();
   }
}
