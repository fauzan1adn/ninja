package br.com.stimuli.loading.loadingtypes
{
   import br.com.stimuli.loading.BulkLoader;
   import flash.display.*;
   import flash.events.*;
   import flash.net.*;
   import flash.system.ApplicationDomain;
   import flash.system.Capabilities;
   import flash.system.LoaderContext;
   import flash.utils.*;
   import ninjasaga.data.Data;
   import ninjasaga.data.StaticVariables;
   
   public class ImageItem extends LoadingItem
   {
      
      public var loader:Loader;
      
      private var _urlLoader:URLLoader;
      
      private var _byVersion:Boolean = false;
      
      public function ImageItem(param1:URLRequest, param2:String, param3:String)
      {
         specificAvailableProps = [BulkLoader.CONTEXT];
         super(param1,param2,param3);
      }
      
      override public function _parseOptions(param1:Object) : Array
      {
         context = param1[BulkLoader.CONTEXT] || null;
         return super._parseOptions(param1);
      }
      
      public function set byVersion(param1:Boolean) : void
      {
         this._byVersion = param1;
      }
      
      private function get isAir() : Boolean
      {
         return Capabilities.playerType == "Desktop";
      }
      
      override public function load() : void
      {
         var _loc1_:URLRequest = null;
         var _loc2_:String = null;
         super.load();
         if(this.isAir)
         {
            _loc1_ = url;
            if(this._byVersion)
            {
               _loc2_ = url.url;
               if(!(StaticVariables.loadType == Data.LOAD_TYPE_LOCAL || _loc2_.indexOf("http://") >= 0 || _loc2_.indexOf("https://") >= 0))
               {
                  _loc1_ = new URLRequest(Data.STATIC_SERVER + "swf/" + Data.BUILD_NO + "/" + _loc2_);
               }
            }
            if(this.isSWF())
            {
               this.loadSWFBytes(_loc1_);
            }
            else
            {
               this.loadImageAir(_loc1_);
            }
         }
         else
         {
            this.loader = new Loader();
            this.loader.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS,onProgressHandler,false,0,true);
            this.loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onCompleteHandler,false,0,true);
            this.loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler,false,100,true);
            this.loader.contentLoaderInfo.addEventListener(Event.OPEN,onStartedHandler,false,0,true);
            this.loader.contentLoaderInfo.addEventListener(HTTPStatusEvent.HTTP_STATUS,super.onHttpStatusHandler,false,0,true);
            this.loader.load(url,context);
         }
      }
      
      private function loadSWFBytes(param1:URLRequest) : void
      {
         this._urlLoader = new URLLoader();
         this._urlLoader.dataFormat = URLLoaderDataFormat.BINARY;
         this._urlLoader.addEventListener(ProgressEvent.PROGRESS,onProgressHandler,false,0,true);
         this._urlLoader.addEventListener(Event.OPEN,onStartedHandler,false,0,true);
         this._urlLoader.addEventListener(Event.COMPLETE,this.onUrlLoaderComplete);
         this._urlLoader.addEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler);
         this._urlLoader.load(param1);
      }
      
      private function onUrlLoaderComplete(param1:Event) : void
      {
         var bytes:ByteArray = null;
         var swfContext:LoaderContext = null;
         swfContext = null;
         var e:Event = param1;
         if(this._urlLoader)
         {
            this._urlLoader.removeEventListener(ProgressEvent.PROGRESS,onProgressHandler);
            this._urlLoader.removeEventListener(Event.OPEN,onStartedHandler);
         }
         bytes = e.target.data as ByteArray;
         swfContext = new LoaderContext();
         swfContext.allowLoadBytesCodeExecution = true;
         try
         {
            swfContext.applicationDomain = new ApplicationDomain(ApplicationDomain.currentDomain);
         }
         catch(err:Error)
         {
            swfContext.applicationDomain = ApplicationDomain.currentDomain;
         }
         this.loader = new Loader();
         this.attachLoaderListeners(this.loader);
         this.loader.loadBytes(bytes,swfContext);
      }
      
      private function loadImageAir(param1:URLRequest) : void
      {
         if(!context)
         {
            context = new LoaderContext();
         }
         context.checkPolicyFile = false;
         try
         {
            context.applicationDomain = new ApplicationDomain(ApplicationDomain.currentDomain);
         }
         catch(err:Error)
         {
         }
         this.loader = new Loader();
         this.attachLoaderListeners(this.loader);
         this.loader.load(param1,context);
      }
      
      private function attachLoaderListeners(param1:Loader) : void
      {
         param1.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS,onProgressHandler,false,0,true);
         param1.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onCompleteHandler,false,0,true);
         param1.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler,false,100,true);
         param1.contentLoaderInfo.addEventListener(Event.OPEN,onStartedHandler,false,0,true);
         param1.contentLoaderInfo.addEventListener(HTTPStatusEvent.HTTP_STATUS,super.onHttpStatusHandler,false,0,true);
      }
      
      public function _onHttpStatusHandler(param1:HTTPStatusEvent) : void
      {
         _httpStatus = param1.status;
         dispatchEvent(param1);
      }
      
      override public function onErrorHandler(param1:Event) : void
      {
         super.onErrorHandler(param1);
      }
      
      override public function onCompleteHandler(param1:Event) : void
      {
         var e:Event = param1;
         try
         {
            _content = this.loader.content;
         }
         catch(err:Error)
         {
            trace("BulkLoader (Error) :: " + this + " :: onCompleteHandler :: error >> " + err);
            _content = new MovieClip();
         }
         this._urlLoader = null;
         super.onCompleteHandler(e);
      }
      
      override public function stop() : void
      {
         try
         {
            if(this.loader)
            {
               this.loader.close();
            }
         }
         catch(e:Error)
         {
         }
         try
         {
            if(this._urlLoader)
            {
               this._urlLoader.close();
            }
         }
         catch(e:Error)
         {
         }
         super.stop();
      }
      
      override public function cleanListeners() : void
      {
         var _loc1_:LoaderInfo = null;
         if(this.loader)
         {
            _loc1_ = this.loader.contentLoaderInfo;
            _loc1_.removeEventListener(ProgressEvent.PROGRESS,onProgressHandler,false);
            _loc1_.removeEventListener(Event.COMPLETE,this.onCompleteHandler,false);
            _loc1_.removeEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler,false);
            _loc1_.removeEventListener(Event.OPEN,onStartedHandler,false);
            _loc1_.removeEventListener(HTTPStatusEvent.HTTP_STATUS,super.onHttpStatusHandler,false);
            _loc1_.removeEventListener(BulkLoader.OPEN,onStartedHandler,false);
         }
         if(this._urlLoader)
         {
            this._urlLoader.removeEventListener(ProgressEvent.PROGRESS,onProgressHandler);
            this._urlLoader.removeEventListener(Event.COMPLETE,this.onUrlLoaderComplete);
            this._urlLoader.removeEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler);
            this._urlLoader.removeEventListener(Event.OPEN,onStartedHandler);
         }
      }
      
      override public function isImage() : Boolean
      {
         return type == BulkLoader.TYPE_IMAGE;
      }
      
      override public function isSWF() : Boolean
      {
         return type == BulkLoader.TYPE_MOVIECLIP;
      }
      
      override public function destroy() : void
      {
         this.stop();
         this.cleanListeners();
         _content = null;
         this.loader = null;
         this._urlLoader = null;
      }
   }
}

