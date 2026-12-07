package br.com.stimuli.loading
{
   import br.com.stimuli.loading.loadingtypes.*;
   import flash.display.*;
   import flash.events.*;
   import flash.media.Sound;
   import flash.net.*;
   import flash.utils.*;
   
   public class BulkLoader extends EventDispatcher
   {
      
      public static var _customTypesExtensions:Object;
      
      public static const VERSION:String = "rev 196 (0.9.9.4)";
      
      public static const TYPE_IMAGE:String = "image";
      
      public static const TYPE_MOVIECLIP:String = "movieclip";
      
      public static const TYPE_SOUND:String = "sound";
      
      public static const TYPE_TEXT:String = "text";
      
      public static const TYPE_XML:String = "xml";
      
      public static const TYPE_VIDEO:String = "video";
      
      public static const AVAILABLE_TYPES:Array = [TYPE_VIDEO,TYPE_XML,TYPE_TEXT,TYPE_SOUND,TYPE_MOVIECLIP,TYPE_IMAGE];
      
      public static var AVAILABLE_EXTENSIONS:Array = ["swf","jpg","jpeg","gif","png","flv","mp3","xml","txt","js"];
      
      public static var IMAGE_EXTENSIONS:Array = ["jpg","jpeg","gif","png"];
      
      public static var MOVIECLIP_EXTENSIONS:Array = ["swf"];
      
      public static var TEXT_EXTENSIONS:Array = ["txt","js","php","asp","py"];
      
      public static var VIDEO_EXTENSIONS:Array = ["flv","f4v","f4p"];
      
      public static var SOUND_EXTENSIONS:Array = ["mp3","f4a","f4b"];
      
      public static var XML_EXTENSIONS:Array = ["xml"];
      
      public static const PROGRESS:String = "progress";
      
      public static const COMPLETE:String = "complete";
      
      public static const HTTP_STATUS:String = "httpStatus";
      
      public static const ERROR:String = "error";
      
      public static const OPEN:String = "open";
      
      public static const CAN_BEGIN_PLAYING:String = "canBeginPlaying";
      
      public static const CHECK_POLICY_FILE:String = "checkPolicyFile";
      
      public static const PREVENT_CACHING:String = "preventCache";
      
      public static const HEADERS:String = "headers";
      
      public static const CONTEXT:String = "context";
      
      public static const ID:String = "id";
      
      public static const PRIORITY:String = "priority";
      
      public static const MAX_TRIES:String = "maxTries";
      
      public static const WEIGHT:String = "weight";
      
      public static const PAUSED_AT_START:String = "pausedAtStart";
      
      public static const GENERAL_AVAILABLE_PROPS:Array = [WEIGHT,MAX_TRIES,HEADERS,ID,PRIORITY,PREVENT_CACHING,"type"];
      
      public static var _instancesCreated:int = 0;
      
      public static var _allLoaders:Object = {};
      
      public static const DEFAULT_NUM_CONNECTIONS:int = 7;
      
      public static const LOG_VERBOSE:int = 0;
      
      public static const LOG_INFO:int = 2;
      
      public static const LOG_WARNINGS:int = 3;
      
      public static const LOG_ERRORS:int = 4;
      
      public static const LOG_SILENT:int = 10;
      
      public static const DEFAULT_LOG_LEVEL:int = 20;
      
      public static var _typeClasses:Object = {
         "image":ImageItem,
         "movieclip":ImageItem,
         "xml":XMLItem,
         "video":VideoItem,
         "sound":SoundItem,
         "text":URLItem
      };
      
      public var _name:String;
      
      public var _id:int;
      
      public var _items:Array = [];
      
      public var _contents:Dictionary = new Dictionary();
      
      public var _additionIndex:int = 0;
      
      public var _numConnections:int = 7;
      
      public var _connections:Array;
      
      public var _loadedRatio:Number = 0;
      
      public var _itemsTotal:int = 0;
      
      public var _itemsLoaded:int = 0;
      
      public var _totalWeight:int = 0;
      
      public var _bytesTotal:int = 0;
      
      public var _bytesTotalCurrent:int = 0;
      
      public var _bytesLoaded:int = 0;
      
      public var _percentLoaded:Number = 0;
      
      public var _weightPercent:Number;
      
      public var avgLatency:Number;
      
      public var speedAvg:Number;
      
      public var _speedTotal:Number;
      
      public var _startTime:int;
      
      public var _endTIme:int;
      
      public var _lastSpeedCheck:int;
      
      public var _lastBytesCheck:int;
      
      public var _speed:Number;
      
      public var totalTime:Number;
      
      public var logLevel:int = 20;
      
      public var _allowsAutoIDFromFileName:Boolean = false;
      
      public var _isRunning:Boolean;
      
      public var _isFinished:Boolean;
      
      public var _isPaused:Boolean = true;
      
      public var _logFunction:Function = trace;
      
      public var _stringSubstitutions:Object;
      
      public function BulkLoader(param1:String, param2:int = 7, param3:int = 20)
      {
         super();
         if(Boolean(_allLoaders[param1]))
         {
            __debug_print_loaders();
            throw new Error("BulkLoader with name\'" + param1 + "\' has already been created.");
         }
         if(!param1)
         {
            throw new Error("Cannot create a BulkLoader instance without a name");
         }
         _allLoaders[param1] = this;
         if(param2 > 0)
         {
            this._numConnections = param2;
         }
         this.logLevel = param3;
         this._name = param1;
         var _loc5_:int = int(_instancesCreated + 1);
         _instancesCreated = _loc5_;
         this._id = _instancesCreated;
         this._additionIndex = 0;
      }
      
      public static function createUniqueNamedLoader(param1:int = 7, param2:int = 20) : BulkLoader
      {
         return new BulkLoader(BulkLoader.getUniqueName(),param1,param2);
      }
      
      public static function getUniqueName() : String
      {
         return "BulkLoader-" + _instancesCreated;
      }
      
      public static function getLoader(param1:String) : BulkLoader
      {
         return BulkLoader._allLoaders[param1] as BulkLoader;
      }
      
      public static function _hasItemInBulkLoader(param1:*, param2:BulkLoader) : Boolean
      {
         var _loc3_:LoadingItem = param2.get(param1);
         if(Boolean(_loc3_) && _loc3_._isLoaded)
         {
            return true;
         }
         return false;
      }
      
      public static function whichLoaderHasItem(param1:*) : BulkLoader
      {
         var _loc2_:BulkLoader = null;
         for each(_loc2_ in _allLoaders)
         {
            if(BulkLoader._hasItemInBulkLoader(param1,_loc2_))
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public static function registerNewType(param1:String, param2:String, param3:Class) : Boolean
      {
         var _loc4_:Array = null;
         if(param1.charAt(0) == ".")
         {
            param1 = param1.substring(1);
         }
         if(AVAILABLE_TYPES.indexOf(param2) == -1)
         {
            if(!Boolean(param3) || !(param3 is LoadingItem))
            {
               throw new Error("[BulkLoader]: When adding a new type and extension, you must determine which class to use");
            }
            _typeClasses[param2] = param3;
            if(!_customTypesExtensions[param2])
            {
               _customTypesExtensions[param2] = [];
               AVAILABLE_TYPES.push(param2);
            }
            _customTypesExtensions[param2].push(param1);
            return true;
         }
         var _loc5_:Object = {
            "IMAGE_EXTENSIONS":TYPE_IMAGE,
            "VIDEO_EXTENSIONS":TYPE_VIDEO,
            "SOUND_EXTENSIONS":TYPE_SOUND,
            "TEXT_EXTENSIONS":TYPE_TEXT
         };
         if(Boolean(_loc4_ = _loc5_[param2]) && _loc4_.indexOf(param1) == -1)
         {
            _loc4_.push(param1);
            return true;
         }
         return false;
      }
      
      public static function removeAllLoaders() : void
      {
         var _loc1_:BulkLoader = null;
         for each(_loc1_ in _allLoaders)
         {
            _loc1_.removeAll();
            _loc1_.clear();
            _loc1_ = null;
         }
         _allLoaders = {};
      }
      
      public static function pauseAllLoaders() : void
      {
         var _loc1_:BulkLoader = null;
         for each(_loc1_ in _allLoaders)
         {
            _loc1_.pauseAll();
         }
      }
      
      public static function truncateNumber(param1:Number, param2:int = 2) : Number
      {
         var _loc3_:int = Math.pow(10,param2);
         return Math.round(param1 * _loc3_) / _loc3_;
      }
      
      public static function guessType(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:String = param1.indexOf("?") > -1 ? param1.substring(0,param1.indexOf("?")) : param1;
         var _loc6_:String = _loc5_.substring(_loc5_.lastIndexOf(".") + 1).toLowerCase();
         if(!Boolean(_loc6_))
         {
            _loc6_ = BulkLoader.TYPE_TEXT;
         }
         if(_loc6_ == BulkLoader.TYPE_IMAGE || BulkLoader.IMAGE_EXTENSIONS.indexOf(_loc6_) > -1)
         {
            _loc2_ = BulkLoader.TYPE_IMAGE;
         }
         else if(_loc6_ == BulkLoader.TYPE_SOUND || BulkLoader.SOUND_EXTENSIONS.indexOf(_loc6_) > -1)
         {
            _loc2_ = BulkLoader.TYPE_SOUND;
         }
         else if(_loc6_ == BulkLoader.TYPE_VIDEO || BulkLoader.VIDEO_EXTENSIONS.indexOf(_loc6_) > -1)
         {
            _loc2_ = BulkLoader.TYPE_VIDEO;
         }
         else if(_loc6_ == BulkLoader.TYPE_XML || BulkLoader.XML_EXTENSIONS.indexOf(_loc6_) > -1)
         {
            _loc2_ = BulkLoader.TYPE_XML;
         }
         else if(_loc6_ == BulkLoader.TYPE_MOVIECLIP || BulkLoader.MOVIECLIP_EXTENSIONS.indexOf(_loc6_) > -1)
         {
            _loc2_ = BulkLoader.TYPE_MOVIECLIP;
         }
         else
         {
            for(_loc3_ in _customTypesExtensions)
            {
               for each(_loc4_ in _customTypesExtensions[_loc3_])
               {
                  if(_loc4_ == _loc6_)
                  {
                     _loc2_ = _loc3_;
                     break;
                  }
                  if(_loc2_)
                  {
                     break;
                  }
               }
            }
            if(!_loc2_)
            {
               _loc2_ = BulkLoader.TYPE_TEXT;
            }
         }
         return _loc2_;
      }
      
      public static function substituteURLString(param1:String, param2:Object) : String
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         if(!param2)
         {
            return param1;
         }
         var _loc5_:RegExp = /(?P<var_name>\{\s*[^\}]*\})/g;
         var _loc6_:Object = _loc5_.exec(param1);
         var _loc7_:String = _loc6_ ? _loc6_.var_name : null;
         var _loc8_:Array = [];
         var _loc9_:int = 0;
         while(Boolean(_loc6_) && Boolean(_loc6_.var_name))
         {
            if(_loc6_.var_name)
            {
               _loc7_ = _loc6_.var_name;
               _loc7_ = _loc7_.replace("{","");
               _loc7_ = _loc7_.replace("}","");
               _loc7_ = _loc7_.replace(/\s*/g,"");
            }
            _loc8_.push({
               "start":_loc6_.index,
               "end":_loc6_.index + _loc6_.var_name.length,
               "changeTo":param2[_loc7_]
            });
            if(++_loc9_ > 400)
            {
               break;
            }
            _loc6_ = _loc5_.exec(param1);
            _loc7_ = _loc6_ ? _loc6_.var_name : null;
         }
         if(_loc8_.length == 0)
         {
            return param1;
         }
         var _loc10_:Array = [];
         var _loc11_:String = param1.substr(0,_loc8_[0].start);
         for each(_loc4_ in _loc8_)
         {
            if(_loc3_)
            {
               _loc11_ = param1.substring(_loc3_.end,_loc4_.start);
            }
            _loc10_.push(_loc11_);
            _loc10_.push(_loc4_.changeTo);
            _loc3_ = _loc4_;
         }
         _loc10_.push(param1.substring(_loc4_.end));
         return _loc10_.join("");
      }
      
      public static function getFileName(param1:String) : String
      {
         if(param1.lastIndexOf("/") == param1.length - 1)
         {
            return getFileName(param1.substring(0,param1.length - 1));
         }
         var _loc2_:int = param1.lastIndexOf("/") + 1;
         var _loc3_:String = param1.substring(_loc2_);
         var _loc4_:int = int(_loc3_.indexOf("."));
         if(_loc4_ == -1)
         {
            if(_loc3_.indexOf("?") > -1)
            {
               _loc4_ = int(_loc3_.indexOf("?"));
            }
            else
            {
               _loc4_ = _loc3_.length;
            }
         }
         return _loc3_.substring(0,_loc4_);
      }
      
      public static function __debug_print_loaders() : void
      {
         var instNames:String = null;
         var theNames:Array = [];
         for each(instNames in BulkLoader._allLoaders)
         {
            theNames.push(instNames);
         }
         theNames.sort();
         trace("All loaders");
         theNames.forEach(function(param1:*, ... rest):void
         {
            trace("\t",param1);
         });
         trace("===========");
      }
      
      public static function __debug_print_num_loaders() : void
      {
         var _loc1_:String = null;
         var _loc2_:int = 0;
         for each(_loc1_ in BulkLoader._allLoaders)
         {
            _loc2_++;
         }
         trace("BulkLoader has ",_loc2_,"instances");
      }
      
      public static function __debug_printStackTrace() : void
      {
         try
         {
            throw new Error("stack trace");
         }
         catch(e:Error)
         {
            trace(e.getStackTrace());
         }
      }
      
      public function hasItem(param1:*, param2:Boolean = true) : Boolean
      {
         var _loc3_:* = undefined;
         var _loc4_:BulkLoader = null;
         if(param2)
         {
            _loc3_ = _allLoaders;
         }
         else
         {
            _loc3_ = [this];
         }
         for each(_loc4_ in _loc3_)
         {
            if(_hasItemInBulkLoader(param1,_loc4_))
            {
               return true;
            }
         }
         return false;
      }
      
      public function add(param1:*, param2:Object = null) : LoadingItem
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(!this._name)
         {
            throw new Error("[BulkLoader] Cannot use an instance that has been cleared from memory (.clear())");
         }
         if(!param1 || !String(param1))
         {
            throw new Error("[BulkLoader] Cannot add an item with a null url");
         }
         param2 ||= {};
         if(param1 is String)
         {
            param1 = new URLRequest(BulkLoader.substituteURLString(param1,this._stringSubstitutions));
            if(param2[HEADERS])
            {
               param1.requestHeaders = param2[HEADERS];
            }
         }
         else if(!param1 is URLRequest)
         {
            throw new Error("[BulkLoader] cannot add object with bad type for url:\'" + param1.url);
         }
         var _loc5_:LoadingItem = this.get(param2[ID]);
         if(_loc5_)
         {
            this.log("Add received an already added id: " + param2[ID] + ", not adding a new item");
            return _loc5_;
         }
         if(param2["type"])
         {
            _loc3_ = param2["type"].toLowerCase();
            if(AVAILABLE_TYPES.indexOf(_loc3_) == -1)
            {
               this.log("add received an unknown type:",_loc3_,"and will cast it to text",LOG_WARNINGS);
            }
         }
         if(!_loc3_)
         {
            _loc3_ = guessType(param1.url);
         }
         ++this._additionIndex;
         _loc5_ = new _typeClasses[_loc3_](param1,_loc3_,_instancesCreated + "_" + String(this._additionIndex));
         if(!param2["id"] && this._allowsAutoIDFromFileName)
         {
            param2["id"] = getFileName(param1.url);
            this.log("Adding automatic id from file name for item:",_loc5_,"( id= " + param2["id"] + " )");
         }
         var _loc6_:Array = _loc5_._parseOptions(param2);
         for each(_loc4_ in _loc6_)
         {
            this.log(_loc4_,LOG_WARNINGS);
         }
         this.log("Added",_loc5_,LOG_VERBOSE);
         _loc5_._addedTime = getTimer();
         _loc5_._additionIndex = this._additionIndex;
         _loc5_.addEventListener(Event.COMPLETE,this._onItemComplete,false,int.MIN_VALUE,true);
         _loc5_.addEventListener(ERROR,this._onItemError,false,0,true);
         _loc5_.addEventListener(Event.OPEN,this._onItemStarted,false,0,true);
         _loc5_.addEventListener(ProgressEvent.PROGRESS,this._onProgress,false,0,true);
         this._items.push(_loc5_);
         this._itemsTotal += 1;
         this._totalWeight += _loc5_.weight;
         this.sortItemsByPriority();
         this._isFinished = false;
         if(!this._isPaused)
         {
            this._loadNext();
         }
         return _loc5_;
      }
      
      public function start(param1:int = -1) : void
      {
         if(param1 > 0)
         {
            this._numConnections = param1;
         }
         if(this._connections)
         {
            this._loadNext();
            return;
         }
         this._startTime = getTimer();
         this._connections = [];
         this._loadNext();
         this._isRunning = true;
         this._lastBytesCheck = 0;
         this._lastSpeedCheck = getTimer();
         this._isPaused = false;
      }
      
      public function reload(param1:*) : Boolean
      {
         var _loc2_:LoadingItem = null;
         if(param1 is LoadingItem)
         {
            _loc2_ = param1;
         }
         else
         {
            _loc2_ = this.get(param1);
         }
         if(!_loc2_)
         {
            return false;
         }
         this._removeFromItems(_loc2_);
         this._removeFromConnections(_loc2_);
         _loc2_.stop();
         _loc2_.cleanListeners();
         _loc2_.status = null;
         this._isFinished = false;
         _loc2_._addedTime = getTimer();
         _loc2_._additionIndex = this._additionIndex++;
         _loc2_.addEventListener(Event.COMPLETE,this._onItemComplete,false,int.MIN_VALUE,true);
         _loc2_.addEventListener(ERROR,this._onItemError,false,0,true);
         _loc2_.addEventListener(Event.OPEN,this._onItemStarted,false,0,true);
         _loc2_.addEventListener(ProgressEvent.PROGRESS,this._onProgress,false,0,true);
         this._items.push(_loc2_);
         this._itemsTotal += 1;
         this._totalWeight += _loc2_.weight;
         this.sortItemsByPriority();
         this._isFinished = false;
         this.loadNow(_loc2_);
         return true;
      }
      
      public function loadNow(param1:*) : Boolean
      {
         var _loc2_:LoadingItem = null;
         var _loc3_:LoadingItem = null;
         if(param1 is LoadingItem)
         {
            _loc2_ = param1;
         }
         else
         {
            _loc2_ = this.get(param1);
         }
         if(!_loc2_)
         {
            return false;
         }
         if(!this._connections)
         {
            this._connections = [];
         }
         if(_loc2_.status == LoadingItem.STATUS_FINISHED || _loc2_.status == LoadingItem.STATUS_STARTED)
         {
            return true;
         }
         if(this._connections.length >= this.numConnections)
         {
            _loc3_ = this._getLeastUrgentOpenedItem();
            this._removeFromConnections(_loc3_);
            _loc3_.status = null;
         }
         _loc2_._priority = this.highestPriority;
         this._loadNext(_loc2_);
         return true;
      }
      
      public function _getLeastUrgentOpenedItem() : LoadingItem
      {
         return LoadingItem(this._connections.sortOn(["priority","bytesRemaining","_additionIndex"],[Array.NUMERIC,Array.DESCENDING,Array.NUMERIC,Array.NUMERIC])[0]);
      }
      
      public function _loadNext(param1:LoadingItem = null) : Boolean
      {
         var next:Boolean = false;
         var checkItem:LoadingItem = null;
         var toLoad:LoadingItem = param1;
         if(this._isFinished)
         {
            return false;
         }
         if(!this._connections)
         {
            this._connections = [];
         }
         this._connections.forEach(function(param1:LoadingItem, ... rest):void
         {
            if(param1.status == LoadingItem.STATUS_ERROR && param1.numTries < param1.maxTries)
            {
               _removeFromConnections(param1);
            }
         });
         next = false;
         if(!toLoad)
         {
            for each(checkItem in this._items)
            {
               if(!checkItem._isLoading && checkItem.status != LoadingItem.STATUS_STOPPED)
               {
                  toLoad = checkItem;
                  break;
               }
            }
         }
         if(toLoad)
         {
            next = true;
            this._isRunning = true;
            if(this._connections.length < this.numConnections)
            {
               this._connections.push(toLoad);
               toLoad.load();
               this.log("Will load item:",toLoad,LOG_INFO);
            }
            if(this._connections.length < this.numConnections)
            {
               this._loadNext();
            }
         }
         return next;
      }
      
      public function _onItemComplete(param1:Event) : void
      {
         var _loc2_:LoadingItem = param1.target as LoadingItem;
         this._removeFromConnections(_loc2_);
         this.log("Loaded ",_loc2_,LOG_INFO);
         this.log("Items to load",this.getNotLoadedItems(),LOG_VERBOSE);
         _loc2_.cleanListeners();
         this._contents[_loc2_.url.url] = _loc2_.content;
         var _loc3_:Boolean = this._loadNext();
         var _loc4_:Boolean = this._isAllDoneP();
         ++this._itemsLoaded;
         if(_loc4_)
         {
            this._onAllLoaded();
         }
      }
      
      public function _updateStats() : void
      {
         var _loc1_:LoadingItem = null;
         this.avgLatency = 0;
         this.speedAvg = 0;
         var _loc2_:Number = 0;
         var _loc3_:int = 0;
         this._speedTotal = 0;
         var _loc4_:Number = 0;
         for each(_loc1_ in this._items)
         {
            if(Boolean(_loc1_._isLoaded) && _loc1_.status != LoadingItem.STATUS_ERROR)
            {
               _loc2_ += _loc1_.latency;
               _loc3_ += _loc1_.bytesTotal;
               _loc4_++;
            }
         }
         this._speedTotal = _loc3_ / 1024 / this.totalTime;
         this.avgLatency = _loc2_ / _loc4_;
         this.speedAvg = this._speedTotal / _loc4_;
      }
      
      public function _removeFromItems(param1:LoadingItem) : Boolean
      {
         var _loc2_:int = int(this._items.indexOf(param1));
         if(_loc2_ > -1)
         {
            this._items.splice(_loc2_,1);
            if(param1._isLoaded)
            {
               --this._itemsLoaded;
            }
            --this._itemsTotal;
            this._totalWeight -= param1.weight;
            this.log("Removing " + param1,LOG_VERBOSE);
            return true;
         }
         return false;
      }
      
      public function _removeFromConnections(param1:*) : Boolean
      {
         if(!this._connections)
         {
            return false;
         }
         var _loc2_:int = int(this._connections.indexOf(param1));
         if(_loc2_ > -1)
         {
            this._connections.splice(_loc2_,1);
            return true;
         }
         return false;
      }
      
      public function _onItemError(param1:BulkErrorEvent) : void
      {
         var bulkErrorEvent:BulkErrorEvent = null;
         var evt:BulkErrorEvent = param1;
         var item:LoadingItem = evt.target as LoadingItem;
         this.log("After " + item.numTries + " I am giving up on " + item.url.url,LOG_ERRORS);
         this.log("Error loading",item,LOG_ERRORS);
         this._removeFromConnections(item);
         evt.stopPropagation();
         bulkErrorEvent = new BulkErrorEvent(BulkErrorEvent.ERROR);
         bulkErrorEvent.errors = this._items.filter(function(param1:LoadingItem, ... rest):Boolean
         {
            return param1.status == LoadingItem.STATUS_ERROR;
         });
         dispatchEvent(bulkErrorEvent);
      }
      
      public function _onItemStarted(param1:Event) : void
      {
         var _loc2_:LoadingItem = param1.target as LoadingItem;
         this.log("Started loading",_loc2_,LOG_INFO);
         dispatchEvent(param1);
      }
      
      public function _onProgress(param1:Event = null) : void
      {
         var _loc2_:BulkProgressEvent = this.getProgressForItems(this._items);
         this._bytesLoaded = _loc2_.bytesLoaded;
         this._bytesTotal = _loc2_.bytesTotal;
         this._weightPercent = _loc2_.weightPercent;
         this._percentLoaded = _loc2_.percentLoaded;
         this._bytesTotalCurrent = _loc2_.bytesTotalCurrent;
         this._loadedRatio = _loc2_.ratioLoaded;
         dispatchEvent(_loc2_);
      }
      
      public function getProgressForItems(param1:Array) : BulkProgressEvent
      {
         var _loc2_:LoadingItem = null;
         var _loc3_:* = undefined;
         this._bytesLoaded = this._bytesTotal = this._bytesTotalCurrent = 0;
         var _loc4_:Number = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Number = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         for each(_loc3_ in param1)
         {
            _loc2_ = _loc3_ is LoadingItem ? _loc3_ : this.get(_loc3_);
            if(_loc2_)
            {
               _loc8_++;
               _loc5_ += _loc2_.weight;
               if(_loc2_.status == LoadingItem.STATUS_STARTED || _loc2_.status == LoadingItem.STATUS_FINISHED || _loc2_.status == LoadingItem.STATUS_STOPPED)
               {
                  _loc10_ += _loc2_._bytesLoaded;
                  _loc12_ += _loc2_._bytesTotal;
                  _loc7_ += _loc2_._bytesLoaded / _loc2_._bytesTotal * _loc2_.weight;
                  if(_loc2_.status == LoadingItem.STATUS_FINISHED)
                  {
                     _loc9_++;
                  }
                  _loc6_++;
               }
            }
         }
         if(_loc6_ != _loc8_)
         {
            _loc11_ = Number.POSITIVE_INFINITY;
         }
         else
         {
            _loc11_ = _loc12_;
         }
         _loc4_ = _loc7_ / _loc5_;
         if(_loc5_ == 0)
         {
            _loc4_ = 0;
         }
         var _loc13_:BulkProgressEvent = new BulkProgressEvent(PROGRESS);
         _loc13_.setInfo(_loc10_,_loc11_,_loc11_,_loc9_,_loc8_,_loc4_);
         return _loc13_;
      }
      
      public function get numConnections() : int
      {
         return this._numConnections;
      }
      
      public function get contents() : Object
      {
         return this._contents;
      }
      
      public function get items() : Array
      {
         return this._items.slice();
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get loadedRatio() : Number
      {
         return this._loadedRatio;
      }
      
      public function get itemsTotal() : int
      {
         return this.items.length;
      }
      
      public function get itemsLoaded() : int
      {
         return this._itemsLoaded;
      }
      
      public function set itemsLoaded(param1:int) : void
      {
         this._itemsLoaded = param1;
      }
      
      public function get totalWeight() : int
      {
         return this._totalWeight;
      }
      
      public function get bytesTotal() : int
      {
         return this._bytesTotal;
      }
      
      public function get bytesLoaded() : int
      {
         return this._bytesLoaded;
      }
      
      public function get bytesTotalCurrent() : int
      {
         return this._bytesTotalCurrent;
      }
      
      public function get percentLoaded() : Number
      {
         return this._percentLoaded;
      }
      
      public function get weightPercent() : Number
      {
         return this._weightPercent;
      }
      
      public function get isRunning() : Boolean
      {
         return this._isRunning;
      }
      
      public function get isFinished() : Boolean
      {
         return this._isFinished;
      }
      
      public function get highestPriority() : int
      {
         var _loc1_:LoadingItem = null;
         var _loc2_:int = int.MIN_VALUE;
         for each(_loc1_ in this._items)
         {
            if(_loc1_.priority > _loc2_)
            {
               _loc2_ = _loc1_.priority;
            }
         }
         return _loc2_;
      }
      
      public function get logFunction() : Function
      {
         return this._logFunction;
      }
      
      public function get allowsAutoIDFromFileName() : Boolean
      {
         return this._allowsAutoIDFromFileName;
      }
      
      public function set allowsAutoIDFromFileName(param1:Boolean) : void
      {
         this._allowsAutoIDFromFileName = param1;
      }
      
      public function getNotLoadedItems() : Array
      {
         return this._items.filter(function(param1:LoadingItem, ... rest):Boolean
         {
            return param1.status != LoadingItem.STATUS_FINISHED;
         });
      }
      
      public function get speed() : Number
      {
         var _loc1_:int = getTimer() - this._lastSpeedCheck;
         var _loc2_:int = (this.bytesLoaded - this._lastBytesCheck) / 1024;
         var _loc3_:int = _loc2_ / (_loc1_ / 1000);
         this._lastSpeedCheck = _loc1_;
         this._lastBytesCheck = this.bytesLoaded;
         return _loc3_;
      }
      
      public function set logFunction(param1:Function) : void
      {
         this._logFunction = param1;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get stringSubstitutions() : Object
      {
         return this._stringSubstitutions;
      }
      
      public function set stringSubstitutions(param1:Object) : void
      {
         this._stringSubstitutions = param1;
      }
      
      public function changeItemPriority(param1:String, param2:int) : Boolean
      {
         var _loc3_:LoadingItem = this.get(param1);
         if(!_loc3_)
         {
            return false;
         }
         _loc3_._priority = param2;
         this.sortItemsByPriority();
         return true;
      }
      
      public function sortItemsByPriority() : void
      {
         this._items.sortOn(["priority","_additionIndex"],[Array.NUMERIC | Array.DESCENDING,Array.NUMERIC]);
      }
      
      public function _getContentAsType(param1:*, param2:Class, param3:Boolean = false) : *
      {
         var key:* = undefined;
         var type:Class = null;
         var item:LoadingItem = null;
         key = undefined;
         type = null;
         var res:* = undefined;
         key = param1;
         type = param2;
         var clearMemory:Boolean = param3;
         if(!this._name)
         {
            throw new Error("[BulkLoader] Cannot use an instance that has been cleared from memory (.clear())");
         }
         item = this.get(key);
         if(!item)
         {
            return null;
         }
         try
         {
            if(item._isLoaded || item.isStreamable() && item.status == LoadingItem.STATUS_STARTED)
            {
               res = item.content as type;
               if(res == null)
               {
                  throw new Error("bad cast");
               }
               if(clearMemory)
               {
                  this.remove(key);
               }
               return res;
            }
         }
         catch(e:Error)
         {
            log("Failed to get content with url: \'" + key + "\'as type:",type,LOG_ERRORS);
         }
         return null;
      }
      
      public function getContent(param1:String, param2:Boolean = false) : *
      {
         return this._getContentAsType(param1,Object,param2);
      }
      
      public function getXML(param1:*, param2:Boolean = false) : XML
      {
         return XML(this._getContentAsType(param1,XML,param2));
      }
      
      public function getText(param1:*, param2:Boolean = false) : String
      {
         return String(this._getContentAsType(param1,String,param2));
      }
      
      public function getSound(param1:*, param2:Boolean = false) : Sound
      {
         return Sound(this._getContentAsType(param1,Sound,param2));
      }
      
      public function getBitmap(param1:String, param2:Boolean = false) : Bitmap
      {
         return Bitmap(this._getContentAsType(param1,Bitmap,param2));
      }
      
      public function getMovieClip(param1:String, param2:Boolean = false) : MovieClip
      {
         return MovieClip(this._getContentAsType(param1,MovieClip,param2));
      }
      
      public function getAVM1Movie(param1:String, param2:Boolean = false) : AVM1Movie
      {
         return AVM1Movie(this._getContentAsType(param1,AVM1Movie,param2));
      }
      
      public function getNetStream(param1:String, param2:Boolean = false) : NetStream
      {
         return NetStream(this._getContentAsType(param1,NetStream,param2));
      }
      
      public function getNetStreamMetaData(param1:String, param2:Boolean = false) : Object
      {
         var _loc3_:NetStream = this.getNetStream(param1,param2);
         return Boolean(_loc3_) ? (this.get(param1) as Object).metaData : null;
      }
      
      public function getBitmapData(param1:*, param2:Boolean = false) : BitmapData
      {
         var key:* = undefined;
         key = undefined;
         key = param1;
         var clearMemory:Boolean = param2;
         try
         {
            return this.getBitmap(key,clearMemory).bitmapData;
         }
         catch(e:Error)
         {
            log("Failed to get bitmapData with url:",key,LOG_ERRORS);
         }
         return null;
      }
      
      public function getSerializedData(param1:*, param2:Boolean = false, param3:Function = null) : *
      {
         var key:* = undefined;
         var encodingFunction:Function = null;
         key = undefined;
         encodingFunction = null;
         var raw:* = undefined;
         var parsed:* = undefined;
         key = param1;
         var clearMemory:Boolean = param2;
         encodingFunction = param3;
         try
         {
            raw = this._getContentAsType(key,Object,clearMemory);
            parsed = encodingFunction.apply(null,[raw]);
            return parsed;
         }
         catch(e:Error)
         {
            log("Failed to parse key:",key,"with encodingFunction:" + encodingFunction,LOG_ERRORS);
         }
         return null;
      }
      
      public function getHttpStatus(param1:*) : int
      {
         var _loc2_:LoadingItem = this.get(param1);
         if(_loc2_)
         {
            return _loc2_.httpStatus;
         }
         return -1;
      }
      
      public function _isAllDoneP() : Boolean
      {
         return this._items.every(function(param1:LoadingItem, ... rest):Boolean
         {
            return param1._isLoaded;
         });
      }
      
      public function _onAllLoaded() : void
      {
         if(this._isFinished)
         {
            return;
         }
         var _loc1_:BulkProgressEvent = new BulkProgressEvent(COMPLETE);
         _loc1_.setInfo(this.bytesLoaded,this.bytesTotal,this.bytesTotalCurrent,this._itemsLoaded,this.itemsTotal,this.weightPercent);
         var _loc2_:BulkProgressEvent = new BulkProgressEvent(PROGRESS);
         _loc2_.setInfo(this.bytesLoaded,this.bytesTotal,this.bytesTotalCurrent,this._itemsLoaded,this.itemsTotal,this.weightPercent);
         this._isRunning = false;
         this._endTIme = getTimer();
         this.totalTime = BulkLoader.truncateNumber((this._endTIme - this._startTime) / 1000);
         this._updateStats();
         this._connections = [];
         this.getStats();
         this._isFinished = true;
         this.log("Finished all",LOG_INFO);
         dispatchEvent(_loc2_);
         dispatchEvent(_loc1_);
      }
      
      public function getStats() : String
      {
         var itemsInfo:Array = null;
         var statsString:String = null;
         var stats:Array = [];
         stats.push("\n************************************");
         stats.push("All items loaded(" + this.itemsTotal + ")");
         stats.push("Total time(s):       " + this.totalTime);
         stats.push("Average latency(s):  " + truncateNumber(this.avgLatency));
         stats.push("Average speed(kb/s): " + truncateNumber(this.speedAvg));
         stats.push("Median speed(kb/s):  " + truncateNumber(this._speedTotal));
         stats.push("KiloBytes total:     " + truncateNumber(this.bytesTotal / 1024));
         itemsInfo = this._items.map(function(param1:LoadingItem, ... rest):String
         {
            return "\t" + param1.getStats();
         });
         stats.push(itemsInfo.join("\n"));
         stats.push("************************************");
         statsString = stats.join("\n");
         this.log(statsString,LOG_VERBOSE);
         return statsString;
      }
      
      public function log(... rest) : void
      {
         var _loc2_:int = isNaN(rest[rest.length - 1]) ? 3 : int(rest.pop());
         if(_loc2_ >= this.logLevel)
         {
            this._logFunction("[BulkLoader] " + rest.join(" "));
         }
      }
      
      public function get(param1:*) : LoadingItem
      {
         var _loc2_:LoadingItem = null;
         if(!param1)
         {
            return null;
         }
         for each(_loc2_ in this._items)
         {
            if(_loc2_._id == param1 || _loc2_.url.url == param1 || _loc2_.url == param1 || param1 is URLRequest && _loc2_.url.url == param1.url)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function remove(param1:*) : Boolean
      {
         var key:* = undefined;
         key = undefined;
         var item:LoadingItem = null;
         var allDone:Boolean = false;
         key = param1;
         try
         {
            if(key is LoadingItem)
            {
               item = key;
            }
            else
            {
               item = this.get(key);
            }
            if(!item)
            {
               return false;
            }
            this._removeFromItems(item);
            this._removeFromConnections(item);
            item.destroy();
            item = null;
            this._onProgress();
            allDone = this._isAllDoneP();
            if(allDone)
            {
               this._onAllLoaded();
            }
            return true;
         }
         catch(e:Error)
         {
            log("Error while removing item from key:" + key,e.getStackTrace(),LOG_ERRORS);
         }
         return false;
      }
      
      public function removeAll() : void
      {
         var _loc1_:LoadingItem = null;
         for each(_loc1_ in this._items.slice())
         {
            this.remove(_loc1_);
         }
         this._items = [];
         this._connections = [];
         this._contents = new Dictionary();
      }
      
      public function clear() : void
      {
         this.removeAll();
         delete _allLoaders[this.name];
         this._name = null;
      }
      
      public function removePausedItems() : Boolean
      {
         var stoppedLoads:Array = this._items.filter(function(param1:LoadingItem, ... rest):Boolean
         {
            return param1.status == LoadingItem.STATUS_STOPPED;
         });
         stoppedLoads.forEach(function(param1:LoadingItem, ... rest):void
         {
            remove(param1);
         });
         this._loadNext();
         return stoppedLoads.length > 0;
      }
      
      public function removeFailedItems() : int
      {
         var numCleared:int = 0;
         var badItems:Array = this._items.filter(function(param1:LoadingItem, ... rest):Boolean
         {
            return param1.status == LoadingItem.STATUS_ERROR;
         });
         numCleared = int(badItems.length);
         badItems.forEach(function(param1:LoadingItem, ... rest):void
         {
            remove(param1);
         });
         this._loadNext();
         return numCleared;
      }
      
      public function pause(param1:*, param2:Boolean = false) : Boolean
      {
         var _loc3_:LoadingItem = param1 is LoadingItem ? param1 : this.get(param1);
         if(!_loc3_)
         {
            return false;
         }
         _loc3_.stop();
         this.log("STOPPED ITEM:",_loc3_,LOG_INFO);
         var _loc4_:Boolean = this._removeFromConnections(_loc3_);
         if(param2)
         {
            this._loadNext();
         }
         return _loc4_;
      }
      
      public function pauseAll() : void
      {
         var _loc1_:LoadingItem = null;
         for each(_loc1_ in this._items)
         {
            this.pause(_loc1_);
         }
         this._isRunning = false;
         this._isPaused = true;
         this.log("Stopping all items",LOG_INFO);
      }
      
      public function resume(param1:*) : Boolean
      {
         var _loc2_:LoadingItem = param1 is LoadingItem ? param1 : this.get(param1);
         this._isPaused = false;
         if(Boolean(_loc2_) && _loc2_.status == LoadingItem.STATUS_STOPPED)
         {
            _loc2_.status = null;
            this._loadNext();
            return true;
         }
         return false;
      }
      
      public function resumeAll() : Boolean
      {
         var affected:Boolean = false;
         this.log("Resuming all items",LOG_VERBOSE);
         affected = false;
         this._items.forEach(function(param1:LoadingItem, ... rest):void
         {
            if(param1.status == LoadingItem.STATUS_STOPPED)
            {
               resume(param1);
               affected = true;
            }
         });
         this._loadNext();
         return affected;
      }
      
      override public function toString() : String
      {
         return "[BulkLoader] name:" + this.name + ", itemsTotal: " + this.itemsTotal + ", itemsLoaded: " + this._itemsLoaded;
      }
   }
}

