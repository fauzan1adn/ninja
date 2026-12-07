package ninjasaga.data
{
   import com.utils.Out;
   import ninjasaga.Central;
   
   public final class TooltipData
   {
      
      public static const TOOLTIP_TYPE_HAIR:String = "hair";
      
      public static const TOOLTIP_TYPE_CLOTHING:String = "set";
      
      public static const TOOLTIP_TYPE_WEAPON:String = "wpn";
      
      public static const TOOLTIP_TYPE_BACKITEM:String = "backitem";
      
      public static const TOOLTIP_TYPE_ACCESSORY:String = "accessory";
      
      public static const TOOLTIP_TYPE_ITEM:String = "item";
      
      public static const TOOLTIP_TYPE_ESSENCE:String = "essence";
      
      public static const TOOLTIP_TYPE_MATERIAL:String = "material";
      
      public static const TOOLTIP_TYPE_CURRENCY:String = "currency";
      
      public static const TOOLTIP_TYPE_SKILL:String = "skill";
      
      public static const TOOLTIP_TYPE_SENJUTSU:String = "senjutsu";
      
      public static const TOOLTIP_TYPE_SKILL_CLASS:String = "skill_class";
      
      public static const TOOLTIP_TYPE_PET:String = "pet";
      
      private static const ALL_NINJUTSU_TYPES:Array = [SkillData.TYPE_WIND,SkillData.TYPE_FIRE,SkillData.TYPE_LIGHTNING,SkillData.TYPE_EARTH,SkillData.TYPE_WATER,SkillData.TYPE_TAIJUTSU,SkillData.TYPE_GENJUTSU];
      
      private static const SKILL_TYPE_BUTTON_NAME_ARR:Array = [ButtonData.WIND,ButtonData.FIRE,ButtonData.THUNDER,ButtonData.EARTH,ButtonData.WATER,ButtonData.TAIJUTSU,ButtonData.GENJUTSU];
      
      public function TooltipData()
      {
         super();
      }
      
      private static function getEffectDescription(param1:Object) : String
      {
         var _loc2_:* = param1.amount;
         var _loc3_:* = param1.chance;
         var _loc4_:* = param1.duration;
         var _loc5_:* = Central.main.langLib.effectDataTxt(param1.type);
         if(!_loc5_)
         {
            return "[" + param1 + "]";
         }
         if(_loc2_ < 0)
         {
            _loc5_ = "<font color=\'#FF0000\'>" + _loc5_ + "</font>";
            _loc2_ *= -1;
            _loc5_ = _loc5_.replace("[increase]","[decrease]");
            _loc5_ = _loc5_.replace("[decrease]","[increase]");
            _loc5_ = _loc5_.replace("[up]","[down]");
            _loc5_ = _loc5_.replace("[down]","[up]");
         }
         else
         {
            _loc5_ = "<font color=\'#0000FF\'>" + _loc5_ + "</font>";
         }
         _loc5_ = _loc5_.replace("[chance]",_loc3_);
         _loc5_ = _loc5_.replace("[amount]",_loc2_);
         _loc5_ = _loc5_.replace("[100-amount]",100 - _loc2_);
         _loc5_ = _loc5_.replace("[duration]",_loc4_ - 1);
         _loc5_ = _loc5_.replace("[increase]",AppData.lang == AppData.ZH ? "增加" : "increase");
         _loc5_ = _loc5_.replace("[decrease]",AppData.lang == AppData.ZH ? "減少" : "decrease");
         _loc5_ = _loc5_.replace("[up]",AppData.lang == AppData.ZH ? "上升" : "");
         return _loc5_.replace("[down]",AppData.lang == AppData.ZH ? "下降" : "");
      }
      
      private static function getGearsetEffectDescription(param1:Object) : *
      {
         var _loc2_:String = Central.main.langLib.getGearsetText(param1.type);
         if(!_loc2_)
         {
            return "DEBUG: gearsetText[\"" + param1.type + "\"] not found";
         }
         _loc2_ = _loc2_.replace("[chance]",param1.chance);
         _loc2_ = _loc2_.replace("[duration]",param1.duration - 1);
         return _loc2_.replace("[amount]",param1.amount);
      }
      
      private static function getExtraEffectDescription(param1:Object) : *
      {
         var _loc2_:int = 0;
         var _loc3_:String = Central.main.langLib.getExtraEffectText(param1.type);
         var _loc4_:String = "";
         _loc2_ = 0;
         while(_loc2_ < param1.enemy.length)
         {
            _loc4_ += _loc4_ == "" ? Central.main.ENEMY_DATA.find(param1.enemy[_loc2_]).name : "/" + Central.main.ENEMY_DATA.find(param1.enemy[_loc2_]).name;
            _loc2_++;
         }
         if(!_loc3_)
         {
            return "";
         }
         _loc3_ = _loc3_.replace("[amount]",param1.amount);
         return _loc3_.replace("[enemy]",_loc4_);
      }
      
      public static function getItemTooltip(param1:String, param2:String, param3:String = "", param4:Object = null) : String
      {
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:* = undefined;
         var _loc13_:Object = null;
         var _loc14_:Object = null;
         var _loc15_:Array = null;
         var _loc16_:int = 0;
         var _loc17_:Object = null;
         var _loc18_:Object = null;
         var _loc19_:String = null;
         var _loc20_:String = null;
         var _loc21_:Array = null;
         var _loc22_:Array = null;
         var _loc23_:Array = null;
         var _loc24_:Object = null;
         var _loc25_:Object = null;
         var _loc26_:int = 0;
         var _loc27_:int = 0;
         var _loc28_:int = 0;
         var _loc29_:* = "";
         var _loc30_:String = "";
         var _loc31_:Boolean = NinjaSaga.isTestMode;
         var _loc32_:Boolean = false;
         if(String(param3).length > 0)
         {
            _loc32_ = true;
         }
         _loc12_ = Central.main.getMainChar();
         loop8:
         switch(param1)
         {
            case TOOLTIP_TYPE_HAIR:
               _loc5_ = Central.main.HAIR_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = String("<b>" + _loc5_.description + "</b>");
                     _loc29_ = _loc29_ + "<br>(" + String(Central.main.langLib.titleTxt(TitleData.HAIRSTYLE)).replace(":","") + ")";
                  }
                  if(Boolean(_loc5_.relate_set) && _loc5_.relate_set != "")
                  {
                     _loc29_ += getGearsetTooltip(_loc5_);
                  }
               }
               break;
            case TOOLTIP_TYPE_CLOTHING:
               _loc14_ = {};
               _loc14_ = _loc12_.getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
               if(_loc14_[param2])
               {
                  _loc5_ = _loc14_[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.CLOTHING_TOOLTIP) + ")";
                     _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc29_ = _loc29_ + "<br><br>" + _loc5_.description;
                     }
                  }
                  if(Boolean(_loc5_.relate_set) && _loc5_.relate_set != "")
                  {
                     _loc29_ += getGearsetTooltip(_loc5_);
                  }
               }
               break;
            case TOOLTIP_TYPE_WEAPON:
               _loc5_ = Central.main.WEAPON_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  _loc7_ = int(Central.main.fetchAdjustedWeaponDamage(_loc5_));
                  _loc8_ = "";
                  _loc9_ = "";
                  if(Boolean(_loc5_.id == "wpn1596" && param4) && Boolean(param4.character != null) && param4.stoneCounter != null)
                  {
                     _loc7_ = int(Central.main.fetchAdjustedWeaponDamage(_loc5_,{
                        "character":param4.character,
                        "stoneCounter":param4.stoneCounter
                     }));
                     _loc8_ = AppData.lang == AppData.ZH ? "(等級 " + param4.stoneCounter + ")" : "(Level " + param4.stoneCounter + ")";
                     if(AppData.lang == AppData.ZH)
                     {
                        _loc9_ = "鑲嵌石： <font color=\'#00AA00\'><stone_amt></font><br>受已鑲嵌石影響，命中率增加 <font color=\'#00AA00\'><val1></font>%；該回合使用過武器攻擊，可增加 <font color=\'#00AA00\'><val2></font>%攻擊傷害，直到下回合完結；減免 <font color=\'#00AA00\'><val3></font>%所受傷害。武器傷害增加 <font color=\'#00AA00\'><val4></font>。另外，受持有者等級值影響，武器傷害增加 <font color=\'#00AA00\'><val5></font>。";
                     }
                     else
                     {
                        _loc9_ = "Implanted Stones: <font color=\'#00AA00\'><stone_amt></font><br>Due to the status of stones, increases accuracy by <font color=\'#00AA00\'><val1></font>%; increases attack damage by <font color=\'#00AA00\'><val2></font>% until the end of next turn after use; reduces <font color=\'#00AA00\'><val3></font>% damage received; weapon damage increases by <font color=\'#00AA00\'><val4></font>.  Furthermore, due to character level, weapon damage increased by <font color=\'#00AA00\'><val5></font>.";
                     }
                     _loc9_ = _loc9_.replace("<stone_amt>",param4.stoneCounter);
                     _loc9_ = _loc9_.replace("<val1>",17 + param4.stoneCounter * 8);
                     _loc9_ = _loc9_.replace("<val2>",15 + param4.stoneCounter * 5);
                     _loc9_ = _loc9_.replace("<val3>",5 + param4.stoneCounter * 5);
                     _loc9_ = _loc9_.replace("<val4>",param4.stoneCounter * 75);
                     _loc9_ = _loc9_.replace("<val5>",param4.character.getData(DBCharacterData.LEVEL));
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + (_loc8_ ? " " + _loc8_ : "") + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                     break;
                  }
                  _loc29_ = String("<b>" + _loc5_.name + (_loc8_ ? " " + _loc8_ : "") + "</b>");
                  _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.WEAPON) + ")";
                  _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                  _loc29_ = _loc29_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc7_ + "</font>";
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = _loc29_ + "<br><br>" + (_loc9_ == "" ? _loc5_.description : _loc9_);
                  }
                  if(Boolean(_loc5_.relate_set) && _loc5_.relate_set != "")
                  {
                     _loc29_ += getGearsetTooltip(_loc5_);
                  }
                  if(Boolean(_loc5_.extra_effect) && _loc5_.extra_effect != null)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc5_.extra_effect.enemy.length)
                     {
                        _loc6_++;
                     }
                     break;
                  }
               }
               break;
            case TOOLTIP_TYPE_BACKITEM:
               _loc5_ = Central.main.BACK_ITEM_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                     break;
                  }
                  _loc29_ = String("<b>" + _loc5_.name + "</b>");
                  _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.btnTxt(ButtonData.BACK_ITEM) + ")";
                  _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + _loc5_.description;
                  }
                  else
                  {
                     _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
                  }
                  if(Boolean(_loc5_.relate_set) && _loc5_.relate_set != "")
                  {
                     _loc29_ += getGearsetTooltip(_loc5_);
                  }
                  if(Boolean(_loc5_.extra_effect) && _loc5_.extra_effect != null)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc5_.extra_effect.enemy.length)
                     {
                        _loc6_++;
                     }
                     break;
                  }
               }
               break;
            case TOOLTIP_TYPE_ACCESSORY:
               _loc5_ = Central.main.ACCESSORY_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.ACCESSORY) + ")";
                     _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": " + _loc5_.description;
                     }
                     else
                     {
                        _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.EFFECT) + ": -";
                     }
                  }
                  if(Boolean(_loc5_.relate_set) && _loc5_.relate_set != "")
                  {
                     _loc29_ += getGearsetTooltip(_loc5_);
                  }
                  if(Boolean(_loc5_.extra_effect) && _loc5_.extra_effect != null)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc5_.extra_effect.enemy.length)
                     {
                        _loc6_++;
                     }
                     break;
                  }
               }
               break;
            case TOOLTIP_TYPE_ITEM:
               _loc5_ = Central.main.ITEM_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                  }
                  else
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.ITEM) + ")";
                     _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                     if(String(_loc5_.description).length > 0)
                     {
                        _loc29_ = _loc29_ + "<br><br>" + _loc5_.description;
                     }
                  }
                  if(Boolean(_loc5_.extra_effect) && _loc5_.extra_effect != null)
                  {
                     Out.debug(null,"hihi");
                     _loc6_ = 0;
                     while(_loc6_ < _loc5_.extra_effect.enemy.length)
                     {
                        Out.debug(null,"hihi999");
                        _loc6_++;
                     }
                     break;
                  }
               }
               break;
            case TOOLTIP_TYPE_ESSENCE:
               _loc5_ = Central.main.ESSENCE_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                     break;
                  }
                  _loc29_ = String("<b>" + _loc5_.name + "</b>");
                  _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE) + ")";
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = _loc29_ + "<br><br>" + _loc5_.description;
                  }
               }
               break;
            case TOOLTIP_TYPE_MATERIAL:
               _loc5_ = Central.main.MATERIAL_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                     break;
                  }
                  _loc29_ = String("<b>" + _loc5_.name + "</b>");
                  _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.MATERIAL) + ")";
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = _loc29_ + "<br><br>" + _loc5_.description;
                  }
               }
               break;
            case TOOLTIP_TYPE_CURRENCY:
               _loc5_ = Central.main.CURRENCY_DATA.find(param2);
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                     break;
                  }
                  _loc29_ = String("<b>" + _loc5_.name + "</b>");
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = _loc29_ + "<br><br>" + _loc5_.description;
                  }
               }
               break;
            case TOOLTIP_TYPE_SKILL:
               if(Central.main.SKILL_DATA[param2])
               {
                  _loc5_ = Central.main.SKILL_DATA[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                     break;
                  }
                  _loc30_ = getSkillTypeName(_loc5_.type);
                  _loc16_ = int(_loc5_.damage);
                  if(_loc5_.skill_hit_num >= 2)
                  {
                     _loc16_ = Math.round(_loc5_.damage * _loc5_.skill_hit_num);
                  }
                  _loc29_ = String("<b>" + _loc5_.name + "</b>");
                  _loc29_ = _loc29_ + "<br>(" + _loc30_ + ")";
                  _loc29_ = _loc29_ + "<br><br>" + Central.main.langLib.titleTxt(TitleData.LEVEL) + ": " + _loc5_.level;
                  _loc11_ = int(_loc5_.id.replace(/skill/,""));
                  _loc10_ = int(_loc5_.cp);
                  if(_loc5_.effect != null)
                  {
                     if(_loc5_.effect.type == BattleData.EFFECT_CLEAR_BUFF_N_INTERNAL_INJURY_THANOS && _loc12_.getWeapon() == "wpn1596")
                     {
                        _loc10_ = 400;
                     }
                  }
                  if(_loc5_.effect != null)
                  {
                     if(_loc5_.effect.type == BattleData.EFFECT_DAMAGE_BONUS_FIX_NUM_THANOS && _loc12_.getWeapon() == "wpn1596")
                     {
                        _loc10_ = 200;
                     }
                  }
                  if(_loc12_.isBattleBuffActive(BattleData.EFFECT_EXCITATION_CP))
                  {
                     _loc10_ = 0;
                  }
                  if(_loc12_.isBattleBuffActive(BattleData.EFFECT_CP_LOCK))
                  {
                     _loc10_ = 0;
                  }
                  if(_loc12_.isBattleBuffActive(BattleData.EFFECT_REDUCE_SELF_CP_CONSUME))
                  {
                     _loc10_ = Math.round(_loc10_ * (1 - int(_loc12_.getBattleBuff()[BattleData.EFFECT_REDUCE_SELF_CP_CONSUME].amount) / 100));
                  }
                  if(_loc12_.isBattleBuffActive(BattleData.EFFECT_REDUCE_CP_REQUIRE))
                  {
                     _loc10_ = Math.round(_loc10_ * (int(_loc12_.getBattleBuff()[BattleData.EFFECT_REDUCE_CP_REQUIRE].amount) / 100));
                  }
                  if(_loc12_.isBattleBuffActive(BattleData.EFFECT_PET_SAVE_CP))
                  {
                     _loc10_ = Math.round(_loc10_ * (1 - _loc12_.getBattleBuff()[BattleData.EFFECT_PET_SAVE_CP].amount / 100));
                  }
                  if(_loc12_.getBackItem())
                  {
                     _loc17_ = Central.main.BACK_ITEM_DATA.find(_loc12_.getBackItem()).effect;
                     for each(_loc13_ in _loc17_)
                     {
                        switch(_loc13_.type)
                        {
                           case BattleData.EFFECT_REDUCE_CP_REQUIRE:
                              if(_loc13_.chance == 100)
                              {
                                 _loc10_ = Math.round(_loc10_ * (1 - _loc17_.amount * 0.01));
                              }
                        }
                     }
                  }
                  if(_loc12_.getWeapon())
                  {
                     _loc18_ = Central.main.WEAPON_DATA.find(_loc12_.getWeapon()).effect;
                     for each(_loc13_ in _loc18_)
                     {
                        switch(_loc13_.type)
                        {
                           case BattleData.EFFECT_REDUCE_CP_REQUIRE:
                              if(_loc13_.amount > 0)
                              {
                                 _loc10_ = Math.round(_loc10_ * (_loc13_.amount / 100));
                              }
                        }
                     }
                  }
                  if(_loc12_.isBattleDebuffActive(BattleData.SKILL_341))
                  {
                     _loc10_ = Math.round(_loc10_ * (int(_loc12_.getBattleDebuff()[BattleData.SKILL_341].amount) / 100));
                  }
                  if(_loc12_.isBattleDebuffActive(BattleData.EFFECT_CUBE_ILLUSION))
                  {
                     _loc10_ = Math.round(_loc10_ * 1.4);
                  }
                  if(_loc12_.isBattleDebuffActive(BloodlineData.EFFECT_EXTRA_CP_USE))
                  {
                     _loc10_ = Math.round(_loc10_ * 2);
                  }
                  if(_loc12_.isBattleDebuffActive(BattleData.EFFECT_TRANSFORM))
                  {
                     _loc10_ = Math.round(_loc10_ * 3);
                  }
                  if(_loc12_.isBattleDebuffActive(BattleData.EFFECT_CP_BLEEDING))
                  {
                     _loc10_ = Math.round(_loc10_ * (int(_loc12_.getBattleDebuff()[BattleData.EFFECT_CP_BLEEDING].amount) * 0.01));
                  }
                  _loc29_ = _loc29_ + "<br><font color=\'#0000FF\'>" + Central.main.langLib.titleTxt(TitleData.CHAKRA) + ": " + _loc10_ + "</font>";
                  if(Boolean(_loc5_.effect) && _loc5_.effect.type == SkillData.EFFECT_TYPE_HEAL)
                  {
                     _loc29_ = _loc29_ + "<br><font color=\'#33CC33\'>" + Central.main.langLib.titleTxt(TitleData.HEAL) + ": " + _loc16_ + "</font>";
                  }
                  else
                  {
                     _loc29_ = _loc29_ + "<br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + _loc16_ + "</font>";
                  }
                  _loc29_ = _loc29_ + "<br>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + _loc5_.cooldown;
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = _loc29_ + "<br><br>" + _loc5_.description;
                  }
                  if(Boolean(_loc5_.extra_effect) && _loc5_.extra_effect != null)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc5_.extra_effect.enemy.length)
                     {
                        _loc6_++;
                     }
                     break;
                  }
               }
               break;
            case TOOLTIP_TYPE_SENJUTSU:
               if(Central.main.SENJUTSU_SKILL_DATA[param2])
               {
                  _loc5_ = Central.main.SENJUTSU_SKILL_DATA[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(param3);
                     break;
                  }
                  _loc19_ = "";
                  _loc20_ = "";
                  _loc21_ = [];
                  _loc22_ = [];
                  _loc23_ = [];
                  _loc24_ = _loc5_;
                  _loc25_ = _loc5_.effect[0];
                  if(param2 == "senjutsu_skill3000")
                  {
                     _loc25_.skill_sp = _loc12_.maxSP;
                  }
                  _loc29_ = String("<b>" + _loc24_.name + "</b>");
                  if(_loc24_.senjutsu_type == SenjutsuData.SKILL_TYPE_PASSIVE)
                  {
                     _loc29_ = _loc29_ + "<br><font color=\'#CC9900\'>(" + Central.main.langLib.titleTxt(TitleData.PASSIVE) + " " + Central.main.langLib.titleTxt(TitleData.SKILL) + ")</font>";
                     _loc29_ = _loc29_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                     _loc29_ = _loc29_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                     _loc29_ = _loc29_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": -</font>";
                  }
                  else
                  {
                     if(_loc25_.skill_damage == 0)
                     {
                        _loc29_ = _loc29_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": -</font>";
                     }
                     else
                     {
                        _loc29_ = _loc29_ + "<br><br><font color=\'#FF0000\'>" + Central.main.langLib.titleTxt(TitleData.DAMAGE) + ": " + String(_loc25_.skill_damage) + "</font>";
                     }
                     if(_loc25_.skill_sp == 0)
                     {
                        _loc29_ = _loc29_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": -</font>";
                     }
                     else
                     {
                        _loc29_ = _loc29_ + "<br><font color=\'#FF5300\'>" + Central.main.langLib.titleTxt(TitleData.SP) + ": " + String(_loc25_.skill_sp) + "</font>";
                     }
                     _loc29_ = _loc29_ + "<br><font color=\'#CC9900\'>" + Central.main.langLib.titleTxt(TitleData.COOLDOWN) + ": " + String(_loc24_.cooldown) + "</font>";
                  }
                  _loc19_ = _loc24_.tooltip;
                  if(String(_loc25_.effect_requirement_1).length > 0)
                  {
                     _loc21_ = _loc25_.effect_requirement_1.split("|");
                  }
                  if(String(_loc25_.effect_requirement_2).length > 0)
                  {
                     _loc22_ = _loc25_.effect_requirement_2.split("|");
                  }
                  if(String(_loc25_.effect_requirement_3).length > 0)
                  {
                     _loc23_ = _loc25_.effect_requirement_3.split("|");
                  }
                  _loc19_ = String(_loc19_).replace(/\[valCHANCETOEFFECT_1\]/g,Math.abs(_loc25_.effect_chancetoeffect_1));
                  _loc19_ = String(_loc19_).replace(/\[valCHANCETOEFFECT_2\]/g,Math.abs(_loc25_.effect_chancetoeffect_2));
                  _loc19_ = String(_loc19_).replace(/\[valCHANCETOEFFECT_3\]/g,Math.abs(_loc25_.effect_chancetoeffect_3));
                  _loc19_ = String(_loc19_).replace(/\[valCHANCETOHIT_1\]/g,Math.abs(_loc25_.effect_chancetohit_1));
                  _loc19_ = String(_loc19_).replace(/\[valCHANCETOHIT_2\]/g,Math.abs(_loc25_.effect_chancetohit_2));
                  _loc19_ = String(_loc19_).replace(/\[valCHANCETOHIT_3\]/g,Math.abs(_loc25_.effect_chancetohit_3));
                  _loc19_ = String(_loc19_).replace(/\[valAMOUNT_1\]/g,Math.abs(_loc25_.effect_amount_1));
                  _loc19_ = String(_loc19_).replace(/\[valAMOUNT_2\]/g,Math.abs(_loc25_.effect_amount_2));
                  _loc19_ = String(_loc19_).replace(/\[valAMOUNT_3\]/g,Math.abs(_loc25_.effect_amount_3));
                  _loc19_ = String(_loc19_).replace(/\[val100minusAMOUNT_1\]/g,String(100 - Number(_loc25_.effect_amount_1)));
                  _loc19_ = String(_loc19_).replace(/\[val100minusAMOUNT_2\]/g,String(100 - Number(_loc25_.effect_amount_2)));
                  _loc19_ = String(_loc19_).replace(/\[val100minusAMOUNT_3\]/g,String(100 - Number(_loc25_.effect_amount_3)));
                  _loc19_ = String(_loc19_).replace(/\[val100plusAMOUNT_1\]/g,String(100 + Number(_loc25_.effect_amount_1)));
                  _loc19_ = String(_loc19_).replace(/\[val100plusAMOUNT_2\]/g,String(100 + Number(_loc25_.effect_amount_2)));
                  _loc19_ = String(_loc19_).replace(/\[val100plusAMOUNT_3\]/g,String(100 + Number(_loc25_.effect_amount_3)));
                  _loc19_ = String(_loc19_).replace(/\[valTURN_1\]/g,Math.abs(int(_loc25_.duration_1) - 1));
                  _loc19_ = String(_loc19_).replace(/\[valTURN_2\]/g,Math.abs(int(_loc25_.duration_2) - 1));
                  _loc19_ = String(_loc19_).replace(/\[valTURN_3\]/g,Math.abs(int(_loc25_.duration_3) - 1));
                  _loc19_ = String(_loc19_).replace(/\[valDAMAGE\]/g,Math.abs(_loc25_.skill_damage));
                  _loc19_ = String(_loc19_).replace(/\[valLEVEL\]/g,Math.abs(_loc25_.skill_level));
                  if(_loc21_.length > 0)
                  {
                     _loc19_ = String(_loc19_).replace(/\[valreqAMOUNT_1\]/g,Math.abs(_loc21_[3]));
                  }
                  if(_loc22_.length > 0)
                  {
                     _loc19_ = String(_loc19_).replace(/\[valreqAMOUNT_2\]/g,Math.abs(_loc22_[3]));
                  }
                  if(_loc23_.length > 0)
                  {
                     _loc19_ = String(_loc19_).replace(/\[valreqAMOUNT_3\]/g,Math.abs(_loc23_[3]));
                  }
                  if(_loc19_ == "")
                  {
                     _loc29_ = String("<font size=\'13\'>" + _loc29_ + "</font>");
                     break;
                  }
                  _loc29_ = String("<font size=\'13\'>" + _loc29_ + "<br>" + _loc19_ + "</font>");
               }
               break;
            case TOOLTIP_TYPE_SKILL_CLASS:
               if(Central.main.SKILL_DATA[param2])
               {
                  _loc5_ = Central.main.SKILL_DATA[param2];
               }
               if(_loc5_)
               {
                  if(Central.main.dataFilter(_loc5_) == false)
                  {
                     return null;
                  }
                  if(_loc32_)
                  {
                     _loc29_ = String("<b>" + _loc5_.name + "</b>");
                     _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[0]);
                     _loc29_ = _loc29_ + "<br>" + param3 + "</font>";
                     break;
                  }
                  _loc28_ = int(_loc5_.special_class);
                  _loc30_ = String(Central.main.langLib.get(1580)[_loc28_ - 1]);
                  switch(param2)
                  {
                     case "skill2004":
                        _loc26_ = int(_loc12_.getLevel()) - 60;
                        if(_loc26_ < 0)
                        {
                           _loc26_ = 0;
                        }
                        _loc27_ = 700 + _loc26_ * 64;
                        break;
                     case "skill2000":
                        _loc26_ = int(_loc12_.getLevel()) - 60;
                        if(_loc26_ < 0)
                        {
                           _loc26_ = 0;
                        }
                        _loc27_ = 1000 + _loc26_ * 70;
                  }
                  _loc29_ = String("<b>" + _loc5_.name + "</b>");
                  _loc29_ = _loc29_ + "<br>(" + _loc30_ + ")";
                  if(String(_loc5_.description).length > 0)
                  {
                     _loc29_ = _loc29_ + "<br><br>" + String(_loc5_.description).replace("[valamount]",_loc27_.toString()).replace("[valamount]",_loc27_.toString());
                  }
               }
               break;
            case TOOLTIP_TYPE_PET:
               _loc15_ = Central.main.PET_DATA.toArray();
               if(_loc15_)
               {
                  if(_loc15_.length > 0)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc15_.length)
                     {
                        if(Central.main.dataFilter(_loc15_[_loc6_]) == false)
                        {
                           return null;
                        }
                        if(_loc15_[_loc6_].id == param2)
                        {
                           if(_loc32_)
                           {
                              _loc29_ = String("<b>" + _loc15_[_loc6_].name + "</b>");
                              _loc29_ = _loc29_ + "<br><br><font color=\'#00FF99\'>" + String(Central.main.langLib.get(1605)[5]);
                              break loop8;
                           }
                           _loc29_ = String("<b>" + _loc15_[_loc6_].name + "</b>");
                           _loc29_ = _loc29_ + "<br>(" + Central.main.langLib.titleTxt(TitleData.PET) + ")";
                           if(String(_loc15_[_loc6_].description).length > 0)
                           {
                              _loc29_ = _loc29_ + "<br><br>" + String(_loc15_[_loc6_].description);
                           }
                           break loop8;
                        }
                        _loc6_++;
                     }
                  }
               }
         }
         return _loc29_;
      }
      
      private static function getGearsetTooltip(param1:Object) : String
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:String = "";
         var _loc8_:Object = Central.main.getMainChar().getGearset();
         var _loc9_:String = "gearset" + param1.relate_set;
         var _loc10_:Object = Central.main.GEAR_SET_DATA.find(_loc9_);
         if(_loc10_ == null)
         {
            return _loc7_;
         }
         var _loc11_:int = _loc8_[_loc9_] ? int(_loc8_[_loc9_]) : 0;
         var _loc12_:Array = _loc10_.member_list;
         _loc7_ += "<br><br><b>" + _loc10_.name + "(" + _loc11_ + "/" + (_loc10_.effect.length + 1) + ")</b></br></br>";
         _loc2_ = 0;
         while(_loc2_ < _loc12_.length)
         {
            _loc3_ = Central.main.toolkit.getItemDataByID(_loc12_[_loc2_]);
            if(_loc3_ !== null)
            {
               if(!(_loc3_.gender != null && _loc3_.gender != Central.main.getMainChar().getGender()))
               {
                  _loc4_ = Central.main.toolkit.getItemType(_loc12_[_loc2_]);
                  _loc5_ = "";
                  switch(_loc4_)
                  {
                     case InventoryData.TYPE_WEAPON:
                        _loc5_ = Central.main.getMainChar().getWeapon();
                        break;
                     case InventoryData.TYPE_BACK_ITEM:
                        _loc5_ = Central.main.getMainChar().getBackItem();
                        break;
                     case InventoryData.TYPE_HAIR:
                        _loc5_ = Central.main.HAIR_DATA ? Central.main.toolkit.getIDBySubData("swfName",Central.main.getMainChar().getHair().replace("hair_",""),Central.main.HAIR_DATA) : "";
                        break;
                     case InventoryData.TYPE_BODY_SET:
                        _loc5_ = Central.main.getMainChar().getBodySet();
                        break;
                     case InventoryData.TYPE_ACCESSORY:
                        _loc5_ = Central.main.getMainChar().getAccessory();
                  }
                  if(_loc5_ == _loc12_[_loc2_])
                  {
                     _loc6_++;
                     _loc7_ += "<br><font color=\'#33CC33\'><b>" + _loc3_.name + "</b></font></br>";
                  }
                  else
                  {
                     _loc7_ += "<br><font color=\'#999999\'><b>" + _loc3_.name + "</b></font></br>";
                  }
               }
            }
            _loc2_++;
         }
         _loc7_ += "<br><br><b>" + (AppData.lang == AppData.ZH ? "套裝效果(" : "Set Effect(s)(") + (_loc6_ > 0 ? _loc6_ - 1 : 0) + "/" + _loc10_.effect.length + ")</b></br></br>";
         _loc2_ = 0;
         while(_loc2_ < _loc10_.effect.length)
         {
            if(_loc6_ - 1 > _loc2_)
            {
               _loc7_ += "<br><font color=\'#33CC33\'><b>" + getGearsetEffectDescription(_loc10_.effect[_loc2_]) + "</b></font></br>";
            }
            else
            {
               _loc7_ += "<br><font color=\'#999999\'><b>" + getGearsetEffectDescription(_loc10_.effect[_loc2_]) + "</b></font></br>";
            }
            _loc2_++;
         }
         return _loc7_;
      }
      
      private static function getExtraEffectTooltip(param1:Object) : String
      {
         var _loc2_:int = 0;
         var _loc3_:String = "";
         var _loc4_:String = "";
         _loc3_ += "<br><br><b>" + (AppData.lang == AppData.ZH ? "額外效果" : "Extra Effect") + "</b></br></br>";
         _loc3_ += "<br>" + (AppData.lang == AppData.ZH ? "有效目標:" : "Target Enemy:") + "</br>";
         _loc2_ = 0;
         while(_loc2_ < param1.extra_effect.enemy.length)
         {
            _loc4_ += _loc4_ == "" ? Central.main.ENEMY_DATA.find(param1.extra_effect.enemy[_loc2_]).name : "/" + Central.main.ENEMY_DATA.find(param1.extra_effect.enemy[_loc2_]).name;
            _loc2_++;
         }
         _loc3_ += "<br>" + _loc4_ + "</br>";
         _loc3_ += "<br><font color=\'#33CC33\'>" + getExtraEffectDescription(param1.extra_effect) + "</font></br>";
         return _loc3_ + ("<br><br>**" + (AppData.lang == AppData.ZH ? "以上額外效果只在 " + param1.extra_effect.event_name + " 期間生效**" : "Above extra effect only active during " + param1.extra_effect.event_name + " **") + "</br></br>");
      }
      
      private static function getSkillTypeName(param1:String) : String
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < ALL_NINJUTSU_TYPES.length)
         {
            if(ALL_NINJUTSU_TYPES[_loc2_] == param1)
            {
               return Central.main.langLib.btnTxt(SKILL_TYPE_BUTTON_NAME_ARR[_loc2_]);
            }
            _loc2_++;
         }
         return null;
      }
   }
}

