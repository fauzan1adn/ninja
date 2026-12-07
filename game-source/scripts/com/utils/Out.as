package com.utils
{
   import de.polygonal.ds.LinkedQueue;
   import flash.external.ExternalInterface;
   import flash.utils.getDefinitionByName;
   
   public final class Out
   {
      
      public static const QUEUE_SIZE:uint = 50;
      
      public static var enabled:Boolean = false;
      
      public static var logger:LinkedQueue = new LinkedQueue();
      
      private static var _dataLogger:LinkedQueue = new LinkedQueue();
      
      private static var _fileInited:Boolean = false;
      
      private static var _fileAvailable:Boolean = false;
      
      private static var _logFile:* = null;
      
      private static var _fileModes:* = null;
      
      private static var _fileStreamCls:* = null;
      
      public function Out()
      {
         super();
      }
      
      private static function isLocalhost() : Boolean
      {
         if(!ExternalInterface.available)
         {
            return false;
         }
         return true;
      }
      
      private static function initFileLog() : void
      {
         var FileCls:Class = null;
         var FileStreamCls:Class = null;
         var FileModeCls:Class = null;
         var appStorage:* = undefined;
         var truncStream:* = undefined;
         if(_fileInited)
         {
            return;
         }
         _fileInited = true;
         try
         {
            FileCls = getDefinitionByName("flash.filesystem.File") as Class;
            FileStreamCls = getDefinitionByName("flash.filesystem.FileStream") as Class;
            FileModeCls = getDefinitionByName("flash.filesystem.FileMode") as Class;
            if(!FileCls || !FileStreamCls || !FileModeCls)
            {
               return;
            }
            _fileStreamCls = FileStreamCls;
            _fileModes = FileModeCls;
            appStorage = FileCls["applicationStorageDirectory"];
            if(!appStorage)
            {
               return;
            }
            _logFile = appStorage.resolvePath("ninja_saga.log");
            truncStream = new FileStreamCls();
            truncStream.open(_logFile,FileModeCls["WRITE"]);
            truncStream.writeUTFBytes("=== ninja_saga.log :: session start " + new Date().toString() + " ===\n");
            truncStream.close();
            _fileAvailable = true;
         }
         catch(e:Error)
         {
            _fileAvailable = false;
         }
      }
      
      private static function writeLine(param1:String) : void
      {
         var _loc2_:* = undefined;
         initFileLog();
         if(!_fileAvailable)
         {
            return;
         }
         try
         {
            _loc2_ = new _fileStreamCls();
            _loc2_.open(_logFile,_fileModes["APPEND"]);
            _loc2_.writeUTFBytes(param1 + "\n");
            _loc2_.close();
         }
         catch(e:Error)
         {
         }
      }
      
      public static function debug(param1:*, param2:String) : void
      {
         if(!enabled)
         {
            return;
         }
         var _loc3_:String = "Out :: Debug :: " + param1 + " :: " + param2;
         if(isLocalhost())
         {
            ExternalInterface.call("console.log",_loc3_);
         }
         trace(_loc3_);
         writeLine(_loc3_);
      }
      
      public static function error(param1:*, param2:String) : void
      {
         var _loc3_:String = "Out :: Error :: " + param1 + " :: " + param2;
         if(logger.size >= QUEUE_SIZE)
         {
            logger.dequeue();
         }
         logger.enqueue(_loc3_);
         if(!enabled)
         {
            return;
         }
         if(isLocalhost())
         {
            ExternalInterface.call("console.log",_loc3_);
         }
         trace(_loc3_);
         writeLine(_loc3_);
      }
      
      public static function data(param1:*, param2:String) : void
      {
         var _loc3_:String = "Out :: Data :: " + param1 + " :: " + param2;
         if(_dataLogger.size >= QUEUE_SIZE)
         {
            _dataLogger.dequeue();
         }
         _dataLogger.enqueue(_loc3_);
         if(!enabled)
         {
            return;
         }
         if(isLocalhost())
         {
            ExternalInterface.call("console.log",_loc3_);
         }
         writeLine(_loc3_);
      }
      
      public static function getLoggerDump() : String
      {
         return logger.dump();
      }
      
      public static function get dataLogger() : String
      {
         return _dataLogger.dump();
      }
   }
}

