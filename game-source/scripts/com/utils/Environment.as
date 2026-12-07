package com.utils
{
   import flash.net.LocalConnection;
   import flash.system.Capabilities;
   
   public class Environment
   {
      
      public function Environment()
      {
         super();
      }
      
      public static function get IS_IN_BROWSER() : Boolean
      {
         return Capabilities.playerType == "ActiveX" || Capabilities.playerType == "PlugIn";
      }
      
      public static function get DOMAIN() : String
      {
         return new LocalConnection().domain;
      }
      
      public static function get IS_IN_AIR() : Boolean
      {
         return Capabilities.playerType == "Desktop";
      }
      
      public static function get IS_NINJASAGA() : Boolean
      {
         return DOMAIN == "ninjasaga.cc";
      }
   }
}

