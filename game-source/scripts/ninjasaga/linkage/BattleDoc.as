package ninjasaga.linkage
{
   import com.utils.GF;
   import com.utils.Out;
   import fl.controls.EnhancedTextArea;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import ninjasaga.Central;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.RankData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol760")]
   public class BattleDoc extends MovieClip
   {
      
      public var detail_box_2:MovieClip;
      
      public var partyMc_1:MovieClip;
      
      public var enemyMc_3:MovieClip;
      
      public var playerPetMc:MovieClip;
      
      public var loseClanTxt:TextField;
      
      public var lbl_battle_result_title:TextField;
      
      public var battleStartMc:MovieClip;
      
      public var detail_box_1:MovieClip;
      
      public var enemyMc_2:MovieClip;
      
      public var lbl_disconnect:TextField;
      
      public var enemyMc_1:MovieClip;
      
      public var enemyPetMc_2:MovieClip;
      
      public var playerMc_1:MovieClip;
      
      public var enemyPetMc_3:MovieClip;
      
      public var loseTotalRepTxt:TextField;
      
      public var SelfWinRepTxt:TextField;
      
      public var mc_pvp_point:MovieClip;
      
      public var goldTxt:TextField;
      
      public var winTotalRepTxt:TextField;
      
      public var loseRepTxt:TextField;
      
      public var okBtn:SimpleButton;
      
      public var timerTxt:TextField;
      
      public var enemyPetMc_1:MovieClip;
      
      public var bgHolder:MovieClip;
      
      public var winRepTxt:TextField;
      
      public var mc_pvp_event_currency:MovieClip;
      
      public var rematchMc:MovieClip;
      
      public var displayHolder:MovieClip;
      
      public var effectHolder:MovieClip;
      
      public var lbl_reputation_lose:TextField;
      
      public var winClanTxt:TextField;
      
      public var noBtn:SimpleButton;
      
      public var itemTitle:TextField;
      
      public var actionBar:BattleActionBar;
      
      public var autoBattleBtn:MovieClip;
      
      public var chatDisplayMc:EnhancedTextArea;
      
      public var partyPetMc1:MovieClip;
      
      public var mc_pvp_currency:MovieClip;
      
      public var statusMc:MovieClip;
      
      public var itemTxt:TextField;
      
      public var skin_0_reward:MovieClip;
      
      public var defeatBarTxt:TextField;
      
      public var signalMc:MovieClip;
      
      public var specialHolder:MovieClip;
      
      public var petStatus:MovieClip;
      
      public var xpTxt:TextField;
      
      public var scrollDisplayMc_2:MovieClip;
      
      public var partyPetMc2:MovieClip;
      
      public var lbl_battle_result_lose:TextField;
      
      public var lbl_reputation_win:TextField;
      
      public var lbl_rematch_title:TextField;
      
      public var atbBar:MovieClip;
      
      public var scrollDisplayMc_3:MovieClip;
      
      public var lbl_battle_result:TextField;
      
      public var partyMc_2:MovieClip;
      
      public var backBtn:SimpleButton;
      
      public var scrollDisplayMc_1:MovieClip;
      
      public var lbl_battle_result_win:TextField;
      
      public var selfLoseRepTxt:TextField;
      
      public var detail_box_3:MovieClip;
      
      public var __setPropDict:Dictionary;
      
      public var __lastFrameProp:int = -1;
      
      private const DEBUG_GOD_MODE_AP_ALLOWED:Boolean = false;
      
      public var PvpCloseUpObj:Object;
      
      private var rematchTimeLimit:int = 0;
      
      private var rematchTimer:Timer;
      
      private var rematchRepeat:int = 0;
      
      private const WATCHER_TITLE_NUDGE_X:Number = 10;
      
      private const WATCHER_SIDE_OFFSET_X:Number = 140;
      
      private const WATCHER_SCALE:Number = 0.75;
      
      private const WATCHER_DODGE_FRAMES:int = 16;
      
      public function BattleDoc()
      {
         addFrameScript(0,this.frame1,6,this.frame7,64,this.frame65,71,this.frame72,75,this.frame76,80,this.frame81,85,this.frame86,90,this.frame91,95,this.frame96,100,this.frame101,105,this.frame106,111,this.frame112,122,this.frame123);
         this.__setPropDict = new Dictionary(true);
         this.PvpCloseUpObj = {};
         super();
         addEventListener(Event.FRAME_CONSTRUCTED,this.__setProp_handler,false,0,true);
      }
      
      public function gotoIdle() : void
      {
         stage.focus = null;
         this.gotoAndStop(Timeline.IDLE);
      }
      
      public function gotoBattleStart() : void
      {
         this.gotoAndPlay(Timeline.START);
      }
      
      public function gotoBattle() : void
      {
         this.gotoAndStop(Timeline.BATTLE);
      }
      
      public function gotoWin() : void
      {
         this.resetCharacterDepth();
         this.gotoAndPlay(Timeline.WIN);
      }
      
      public function gotoPvPWin() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_win");
      }
      
      public function gotoPvPWinQuick() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_win_2015a");
      }
      
      public function gotoPvPaiWin() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_win_ai");
      }
      
      public function gotoPvPailose() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_lose_ai");
      }
      
      public function gotoPveWin() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pve_win");
      }
      
      public function gotoPvPWinTournament() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_win_2015a");
      }
      
      public function gotoPvPLose() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_lose");
      }
      
      public function gotoPvPLoseQuick() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_lose_2015a");
      }
      
      public function gotoPvPLoseTournament() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("pvp_lose_2015a");
      }
      
      public function gotoClanResult() : void
      {
         this.resetCharacterDepth();
         this.gotoAndStop("clan_result");
      }
      
      private function onClanResult() : void
      {
         Central.battle.onClanResult();
      }
      
      public function resetCharacterDepth() : void
      {
         this.setChildIndex(this["bgHolder"],0);
         this.setChildIndex(this["partyMc_2"],0 + 6);
         this.setChildIndex(this["playerMc_1"],0 + 4);
         this.setChildIndex(this["partyMc_1"],0 + 2);
         this.setChildIndex(this["partyPetMc2"],0 + 5);
         this.setChildIndex(this["playerPetMc"],0 + 3);
         this.setChildIndex(this["partyPetMc1"],0 + 1);
         this.setChildIndex(this["enemyMc_3"],0 + 12);
         this.setChildIndex(this["enemyMc_1"],0 + 10);
         this.setChildIndex(this["enemyMc_2"],0 + 8);
         this.setChildIndex(this["enemyPetMc_3"],0 + 11);
         this.setChildIndex(this["enemyPetMc_1"],0 + 9);
         this.setChildIndex(this["enemyPetMc_2"],0 + 7);
      }
      
      private function onInit() : void
      {
         var i:uint = 0;
         var j:int = 0;
         var mainChar:* = undefined;
         i = 0;
         var petSwf:MovieClip = null;
         var swf:MovieClip = null;
         i = 0;
         var enemyArr:Array = null;
         var partyNpc:Array = null;
         var partyMembers:Array = null;
         var singleBattle:Boolean = false;
         var member:* = undefined;
         var enemy:* = undefined;
         var aiChars:Array = null;
         var char:* = undefined;
         var charId:String = null;
         var teamA:Array = null;
         var teamB:Array = null;
         var selfTeam:Array = null;
         var opponentsTeam:Array = null;
         var teamAPost:int = 0;
         var teamBPost:int = 0;
         var opponents:Array = null;
         var opponent:* = undefined;
         var opponentId:String = null;
         var MAX_PARTY_MENBER:int = 0;
         var tmpInt:int = 0;
         var tmpMC:MovieClip = null;
         var clickMask:Sprite = null;
         var team:String = null;
         var post:String = null;
         var setMainCharMc:String = null;
         var setMainPetMc:String = null;
         var teamPostMc:String = null;
         var teamPetPostMc:String = null;
         var charTeam:String = null;
         var havePlayer:Boolean = false;
         this.stop();
         Central.battle.initBattle(this);
         i = 0;
         j = 0;
         mainChar = Central.main.getMainChar();
         mainChar.isDead = false;
         mainChar.playStandby();
         if(this.onInitIsMainCharacterHack(mainChar) && !this.DEBUG_GOD_MODE_AP_ALLOWED)
         {
            Central.main.onError("297","");
            return;
         }
         this["detail_box_" + 1].visible = false;
         this["detail_box_" + 2].visible = false;
         this["detail_box_" + 3].visible = false;
         if(Central.battle.type == Central.battle.TYPE_LOCAL)
         {
            swf = mainChar.getSwf();
            swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
            swf.scaleY *= Data.BATTLE_CHAR_SCALE;
            this["playerMc_1"]["charMc"].addChild(swf);
            mainChar.setCharMc(this["playerMc_1"]["charMc"]);
            mainChar.updateBattleFrame();
            if(mainChar.pet)
            {
               trace(">>>>>>>>>>>>>>>>>>>>>>>>>>>mainChar.pet is not null");
               petSwf = mainChar.pet.getSwf();
               petSwf.scaleX *= -Data.BATTLE_CHAR_SCALE;
               petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
               this["playerPetMc"]["charMc"].addChild(petSwf);
               mainChar.pet.playStandby();
               mainChar.pet.setCharMc(this["playerPetMc"]["charMc"]);
               mainChar.pet.updateBattleFrame();
               Central.battle.addPet(mainChar.pet);
            }
            else
            {
               this["playerPetMc"].visible = false;
            }
            i = 1;
            while(i <= 2)
            {
               this["partyMc_" + i].visible = false;
               this["partyPetMc" + i].visible = false;
               i++;
            }
            i = 1;
            while(i <= 3)
            {
               this["enemyPetMc_" + String(i)].visible = false;
               i++;
            }
         }
         if(Central.battle.type == Central.battle.TYPE_LOCAL)
         {
            partyNpc = Central.main.getPartyNpc();
            partyMembers = Central.main.partyMembers;
            singleBattle = false;
            if(Central.mission.curMission)
            {
               if(Central.mission.curMission.singleBattle == true)
               {
                  singleBattle = true;
               }
            }
            if(partyNpc)
            {
               i = 0;
               while(i < partyNpc.length)
               {
                  if(!partyNpc[i].isDead)
                  {
                     member = partyNpc[i];
                     if(this.onInitIsPartyCharacterHack(member) && !this.DEBUG_GOD_MODE_AP_ALLOWED)
                     {
                        Central.main.onError("2979","");
                        return;
                     }
                  }
                  i++;
               }
            }
            j = 0;
            if(Boolean(partyNpc) && Boolean(Central.battle.subType != BattleData.SUBTYPE_CLAN) && singleBattle == false)
            {
               i = 0;
               while(i < partyNpc.length)
               {
                  if(!partyNpc[i].isDead)
                  {
                     member = partyNpc[i];
                     if(Central.mission.curMission == null)
                     {
                        member.restoreOriginalStatus();
                        member.isDead = false;
                     }
                     member.playStandby();
                     swf = member.getSwf();
                     swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                     swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     this["partyMc_" + (j + 1)]["charMc"].addChild(swf);
                     this["partyMc_" + (j + 1)].visible = true;
                     this["partyMc_" + (j + 1)].char = member;
                     member.setCharMc(this["partyMc_" + (j + 1)]["charMc"]);
                     Central.battle.addParty(member);
                     if(member.pet)
                     {
                        petSwf = member.pet.getSwf();
                        petSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
                        petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        this["partyPetMc" + String(j + 1)]["charMc"].addChild(petSwf);
                        this["partyPetMc" + String(j + 1)].visible = true;
                        member.pet.playStandby();
                        member.pet.restoreOriginalStatus();
                        member.pet.setCharMc(this["partyPetMc" + String(j + 1)]["charMc"]);
                        member.pet.updateBattleFrame();
                        Central.battle.addPet(member.pet);
                     }
                     else
                     {
                        this["partyPetMc" + String(j + 1)].visible = false;
                     }
                     j++;
                  }
                  i++;
               }
            }
            if(partyMembers != null)
            {
               i = 0;
               while(i < partyMembers.length)
               {
                  if(!partyMembers[i].isDead)
                  {
                     member = partyMembers[i];
                     if(Data.LEVEL_HACK_SKIP.indexOf(Central.mission.curMissionID) < 0)
                     {
                        if(this.isLevelHack(member))
                        {
                           Central.main.onError("2978","");
                           return;
                        }
                     }
                     if(Central.mission.curMission == null)
                     {
                        member.restoreOriginalStatus();
                        member.isDead = false;
                     }
                     member.playStandby();
                     swf = member.getSwf();
                     swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                     swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     this["partyMc_" + (j + 1)]["charMc"].addChild(swf);
                     this["partyMc_" + (j + 1)].visible = true;
                     this["partyMc_" + (j + 1)].char = member;
                     member.setCharMc(this["partyMc_" + (j + 1)]["charMc"]);
                     Central.battle.addParty(member);
                     if(member.pet)
                     {
                        petSwf = member.pet.getSwf();
                        petSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
                        petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        this["partyPetMc" + String(j + 1)]["charMc"].addChild(petSwf);
                        this["partyPetMc" + String(j + 1)].visible = true;
                        member.pet.playStandby();
                        member.pet.restoreOriginalStatus();
                        member.pet.setCharMc(this["partyPetMc" + String(j + 1)]["charMc"]);
                        member.pet.updateBattleFrame();
                        Central.battle.addPet(member.pet);
                     }
                     else
                     {
                        this["partyPetMc" + String(j + 1)].visible = false;
                     }
                     j++;
                  }
                  i++;
               }
            }
            enemyArr = Central.main.getEnemy();
            if(enemyArr == null)
            {
               aiChars = Central.main.getAIChars();
               i = 0;
               while(i < aiChars.length)
               {
                  char = aiChars[i];
                  char.restoreOriginalStatus();
                  char.isDead = false;
                  char.playStandby();
                  swf = char.getSwf();
                  swf.scaleX *= Data.BATTLE_CHAR_SCALE;
                  swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                  this["enemyMc_" + (i + 1)]["charMc"].addChild(swf);
                  this["enemyMc_" + (i + 1)].visible = true;
                  this["enemyMc_" + (i + 1)].char = char;
                  char.setCharMc(this["enemyMc_" + (i + 1)]["charMc"]);
                  Central.battle.addEnemy(char);
                  if(char.pet)
                  {
                     petSwf = char.pet.getSwf();
                     petSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
                     petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     this["enemyPetMc_" + String(i + 1)]["charMc"].addChild(petSwf);
                     this["enemyPetMc_" + String(i + 1)].visible = true;
                     char.pet.playStandby();
                     char.pet.restoreOriginalStatus();
                     char.pet.setCharMc(this["enemyPetMc_" + String(i + 1)]["charMc"]);
                     char.pet.updateBattleFrame();
                     char.pet.side = BattleData.SIDE_HOSTILE;
                     Central.battle.addPet(char.pet);
                  }
                  else
                  {
                     this["enemyPetMc_" + String(i + 1)].visible = false;
                  }
                  i++;
               }
               i = 3;
               while(i > aiChars.length)
               {
                  this["enemyMc_" + i].visible = false;
                  i--;
               }
            }
            else
            {
               i = 0;
               while(i < enemyArr.length)
               {
                  enemy = Central.main.createEnemy(enemyArr[i]);
                  enemy.isDead = false;
                  enemy.playStandby();
                  swf = enemy.getSwf();
                  swf.scaleX *= Data.BATTLE_CHAR_SCALE;
                  swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                  this["enemyMc_" + (i + 1)]["charMc"].addChild(swf);
                  this["enemyMc_" + (i + 1)].visible = true;
                  this["enemyMc_" + (i + 1)].char = enemy;
                  enemy.setCharMc(this["enemyMc_" + (i + 1)]["charMc"]);
                  Central.battle.addEnemy(enemy);
                  i++;
               }
               i = 3;
               while(i > enemyArr.length)
               {
                  this["enemyMc_" + i].visible = false;
                  i--;
               }
            }
         }
         if(Central.battle.type == Central.battle.TYPE_NETWORK)
         {
            charId = Central.main.getMainChar().getData(DBCharacterData.ID);
            teamA = Central.main.PvpTeamA;
            teamB = Central.main.PvpTeamB;
            teamAPost = 0;
            teamBPost = 0;
            opponents = Central.main.battleChars;
            if(Central.main.PvpPlayerPlace == "quick")
            {
               i = 1;
               while(i <= 2)
               {
                  this["partyMc_" + i].charID = null;
                  this["partyMc_" + i].visible = false;
                  this["partyPetMc" + i].visible = false;
                  i++;
               }
               i = 1;
               while(i <= 3)
               {
                  this["enemyPetMc_" + String(i)].visible = false;
                  i++;
               }
               i = 1;
               while(i <= 3)
               {
                  try
                  {
                     this["enemyMc_" + i].charID = null;
                     this["enemyMc_" + i].visible = false;
                  }
                  catch(err:Error)
                  {
                     Out.error("BattleDoc.as >> "," no >> enemyMc_ " + i);
                  }
                  i++;
               }
            }
            else if(Central.main.PvpPlayerPlace == "tournament")
            {
               i = 1;
               while(i <= 2)
               {
                  this["partyMc_" + i].charID = null;
                  this["partyMc_" + i].visible = false;
                  this["partyPetMc" + i].visible = false;
                  i++;
               }
               i = 1;
               while(i <= 3)
               {
                  this["enemyPetMc_" + String(i)].visible = false;
                  i++;
               }
               i = 1;
               while(i <= 3)
               {
                  try
                  {
                     this["enemyMc_" + i].charID = null;
                     this["enemyMc_" + i].visible = false;
                  }
                  catch(err:Error)
                  {
                     Out.error("BattleDoc.as >> "," no >> enemyMc_ " + i);
                  }
                  i++;
               }
            }
            else if(Central.main.PvpPlayerPlace == "private" || Boolean(Central.main.pvpSpectator) && Boolean(Central.main.PvpPlayerPlace == "battle"))
            {
               this["playerPetMc"].visible = false;
               this["partyPetMc1"].visible = false;
               this["partyPetMc2"].visible = false;
               this["enemyPetMc_1"].visible = false;
               this["enemyPetMc_2"].visible = false;
               this["enemyPetMc_3"].visible = false;
               this["partyMc_1"].charID = null;
               this["partyMc_2"].charID = null;
               this["enemyMc_2"].charID = null;
               this["enemyMc_3"].charID = null;
               switch(Central.main.PvpPVMode)
               {
                  case 1:
                     this["partyMc_1"].visible = false;
                     this["partyMc_2"].visible = false;
                     this["enemyMc_2"].visible = false;
                     this["enemyMc_3"].visible = false;
                     break;
                  case 2:
                     this["partyMc_2"].visible = false;
                     this["enemyMc_3"].visible = false;
                     break;
                  case 3:
               }
            }
            else if(Central.main.PvpPlayerPlace == "PVE")
            {
               this["playerPetMc"].visible = false;
               this["partyPetMc1"].visible = false;
               this["partyPetMc2"].visible = false;
               this["enemyPetMc_1"].visible = false;
               this["enemyPetMc_2"].visible = false;
               this["enemyPetMc_3"].visible = false;
               this["partyMc_1"].charID = null;
               this["partyMc_2"].charID = null;
               this["enemyMc_2"].charID = null;
               this["enemyMc_3"].charID = null;
               enemyArr = Central.main.getEnemy();
               i = 0;
               while(i < enemyArr.length)
               {
                  if(Boolean(enemyArr[i].limb) && enemyArr[i].limb > 1)
                  {
                     switch(i)
                     {
                        case 0:
                           tmpInt = 1;
                           break;
                        case 1:
                           tmpInt = 0;
                           break;
                        default:
                           tmpInt = int(i);
                     }
                  }
                  else
                  {
                     tmpInt = int(i);
                  }
                  enemyArr[i].PvEID = Boolean(enemyArr[i].limb) && enemyArr[i].limb > 1 ? enemyArr[i].id.replace("enemy","") + tmpInt : enemyArr[i].id.replace("enemy","");
                  enemy = Central.main.createEnemy(enemyArr[i]);
                  trace("enemy.getCharacterId()" + enemy.getCharacterId());
                  trace("enemy.PvEID()" + enemyArr[i].name);
                  enemy.isDead = false;
                  enemy.playStandby();
                  swf = enemy.getSwf();
                  swf.scaleX *= Data.BATTLE_CHAR_SCALE;
                  swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                  if(enemyArr[i].id == "enemy210")
                  {
                     swf.scaleX *= 2;
                     swf.scaleY *= 2;
                  }
                  if(Boolean(enemyArr[i].limb) && enemyArr[i].limb > 1)
                  {
                     if(i == 0)
                     {
                        this["enemyMc_" + (i + 1)]["charMc"].addChild(swf);
                     }
                     else
                     {
                        tmpMC = new MovieClip();
                        clickMask = new Sprite();
                        tmpMC.addChild(clickMask);
                        clickMask.graphics.beginFill(255);
                        clickMask.graphics.drawRect(-140,-80,200,100);
                        clickMask.graphics.endFill();
                        clickMask.alpha = 0;
                        this["enemyMc_" + (i + 1)]["charMc"].addChild(tmpMC);
                        this.setChildIndex(this["enemyMc_" + (i + 1)],13);
                     }
                  }
                  else
                  {
                     this["enemyMc_" + (i + 1)]["charMc"].addChild(swf);
                  }
                  this["enemyMc_" + (i + 1)].visible = true;
                  this["enemyMc_" + (i + 1)].char = enemy;
                  enemy.setCharMc(this["enemyMc_" + (i + 1)]["charMc"]);
                  Central.battle.addEnemy(enemy);
                  i++;
               }
               i = 3;
               while(i > enemyArr.length)
               {
                  this["enemyMc_" + i].visible = false;
                  i--;
               }
               MAX_PARTY_MENBER = 2;
               i = 0;
               while(i < MAX_PARTY_MENBER)
               {
                  if(i >= Central.main.PvpTeamA.length - 1)
                  {
                     this["partyMc_" + (i + 1)].visible = false;
                  }
                  i++;
               }
            }
            if(Central.main.PvpPlayerPost == "quick")
            {
               Central.main.PvpMainCharMc = "playerMc_1";
               swf = mainChar.getSwf();
               swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
               swf.scaleY *= Data.BATTLE_CHAR_SCALE;
               if(this["playerMc_1"]["charMc"].numChildren == 0)
               {
                  this["playerMc_1"]["charMc"].addChild(swf);
               }
               mainChar.setCharMc(this["playerMc_1"]["charMc"]);
               mainChar.updateBattleFrame();
               if(mainChar.pet)
               {
                  trace(">>>>>>>>>>>>>>>>>>>>>>>>>>>mainChar.pet is not null");
                  petSwf = mainChar.pet.getSwf();
                  petSwf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                  petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                  if(this["playerPetMc"]["charMc"].numChildren == 0)
                  {
                     this["playerPetMc"]["charMc"].addChild(petSwf);
                     this["playerPetMc"]["charMc"].char = mainChar.pet;
                  }
                  mainChar.pet.playStandby();
                  mainChar.pet.setCharMc(this["playerPetMc"]["charMc"]);
                  mainChar.pet.updateBattleFrame();
                  Central.battle.addPet(mainChar.pet);
               }
               else
               {
                  this["playerPetMc"].visible = false;
               }
               if(teamA.indexOf(charId) >= 0)
               {
                  selfTeam = teamA;
                  opponentsTeam = teamB;
               }
               else if(teamB.indexOf(charId) >= 0)
               {
                  selfTeam = teamB;
                  opponentsTeam = teamA;
               }
               i = 0;
               while(i < opponents.length)
               {
                  opponent = opponents[i];
                  opponentId = opponent.getData(DBCharacterData.ID);
                  opponent.restoreOriginalStatus();
                  opponent.isDead = false;
                  opponent.playStandby();
                  swf = opponent.getSwf();
                  if(selfTeam.indexOf(opponentId) >= 0)
                  {
                     teamAPost++;
                     swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                     swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     if(this["partyMc_" + teamAPost]["charMc"].numChildren == 0)
                     {
                        this["partyMc_" + teamAPost]["charMc"].addChild(swf);
                     }
                     this["partyMc_" + teamAPost].charID = opponentId;
                     this["partyMc_" + teamAPost].visible = true;
                     this["partyMc_" + teamAPost].char = opponent;
                     opponent.setCharMc(this["partyMc_" + teamAPost]["charMc"]);
                     Central.battle.addParty(opponent);
                     if(opponent.pet)
                     {
                        petSwf = opponent.pet.getSwf();
                        petSwf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                        petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        if(this["partyPetMc" + teamAPost]["charMc"].numChildren == 0)
                        {
                           this["partyPetMc" + teamAPost]["charMc"].addChild(petSwf);
                           this["partyPetMc" + teamAPost]["charMc"].char = opponent.pet;
                        }
                        this["partyPetMc" + teamAPost].visible = true;
                        opponent.pet.playStandby();
                        opponent.pet.restoreOriginalStatus();
                        opponent.pet.setCharMc(this["partyPetMc" + teamAPost]["charMc"]);
                        opponent.pet.updateBattleFrame();
                        opponent.pet.side = BattleData.SIDE_HOSTILE;
                        Central.battle.addPet(opponent.pet);
                     }
                  }
                  else if(opponentsTeam.indexOf(opponentId) >= 0)
                  {
                     teamBPost++;
                     swf.scaleX *= Data.BATTLE_CHAR_SCALE;
                     swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     if(this["enemyMc_" + teamBPost]["charMc"].numChildren == 0)
                     {
                        this["enemyMc_" + teamBPost]["charMc"].addChild(swf);
                     }
                     this["enemyMc_" + teamBPost].charID = opponentId;
                     this["enemyMc_" + teamBPost].visible = true;
                     this["enemyMc_" + teamBPost].char = opponent;
                     opponent.setCharMc(this["enemyMc_" + teamBPost]["charMc"]);
                     Central.battle.addEnemy(opponent);
                     if(opponent.pet)
                     {
                        petSwf = opponent.pet.getSwf();
                        petSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
                        petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        if(this["enemyPetMc_" + teamBPost]["charMc"].numChildren == 0)
                        {
                           this["enemyPetMc_" + teamBPost]["charMc"].addChild(petSwf);
                        }
                        this["enemyPetMc_" + teamBPost].visible = true;
                        opponent.pet.playStandby();
                        opponent.pet.restoreOriginalStatus();
                        opponent.pet.setCharMc(this["enemyPetMc_" + teamBPost]["charMc"]);
                        opponent.pet.updateBattleFrame();
                        opponent.pet.side = BattleData.SIDE_HOSTILE;
                        Central.battle.addPet(opponent.pet);
                     }
                  }
                  i++;
               }
            }
            else if(Central.main.PvpPlayerPost == "tournament")
            {
               Central.main.PvpMainCharMc = "playerMc_1";
               swf = mainChar.getSwf();
               swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
               swf.scaleY *= Data.BATTLE_CHAR_SCALE;
               if(this["playerMc_1"]["charMc"].numChildren == 0)
               {
                  this["playerMc_1"]["charMc"].addChild(swf);
               }
               mainChar.setCharMc(this["playerMc_1"]["charMc"]);
               mainChar.updateBattleFrame();
               if(mainChar.pet)
               {
                  trace(">>>>>>>>>>>>>>>>>>>>>>>>>>>mainChar.pet is not null");
                  petSwf = mainChar.pet.getSwf();
                  petSwf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                  petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                  if(this["playerPetMc"]["charMc"].numChildren == 0)
                  {
                     this["playerPetMc"]["charMc"].addChild(petSwf);
                     this["playerPetMc"]["charMc"].char = mainChar.pet;
                  }
                  mainChar.pet.playStandby();
                  mainChar.pet.setCharMc(this["playerPetMc"]["charMc"]);
                  mainChar.pet.updateBattleFrame();
                  Central.battle.addPet(mainChar.pet);
               }
               else
               {
                  this["playerPetMc"].visible = false;
               }
               if(teamA.indexOf(charId) >= 0)
               {
                  selfTeam = teamA;
                  opponentsTeam = teamB;
               }
               else if(teamB.indexOf(charId) >= 0)
               {
                  selfTeam = teamB;
                  opponentsTeam = teamA;
               }
               i = 0;
               while(i < opponents.length)
               {
                  opponent = opponents[i];
                  opponentId = opponent.getData(DBCharacterData.ID);
                  opponent.restoreOriginalStatus();
                  opponent.isDead = false;
                  opponent.playStandby();
                  swf = opponent.getSwf();
                  if(selfTeam.indexOf(opponentId) >= 0)
                  {
                     teamAPost++;
                     swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                     swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     if(this["partyMc_" + teamAPost]["charMc"].numChildren == 0)
                     {
                        this["partyMc_" + teamAPost]["charMc"].addChild(swf);
                     }
                     this["partyMc_" + teamAPost].charID = opponentId;
                     this["partyMc_" + teamAPost].visible = true;
                     this["partyMc_" + teamAPost].char = opponent;
                     opponent.setCharMc(this["partyMc_" + teamAPost]["charMc"]);
                     Central.battle.addParty(opponent);
                     if(opponent.pet)
                     {
                        petSwf = opponent.pet.getSwf();
                        petSwf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                        petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        if(this["partyPetMc" + teamAPost]["charMc"].numChildren == 0)
                        {
                           this["partyPetMc" + teamAPost]["charMc"].addChild(petSwf);
                           this["partyPetMc" + teamAPost]["charMc"].char = opponent.pet;
                        }
                        this["partyPetMc" + teamAPost].visible = true;
                        opponent.pet.playStandby();
                        opponent.pet.restoreOriginalStatus();
                        opponent.pet.setCharMc(this["partyPetMc" + teamAPost]["charMc"]);
                        opponent.pet.updateBattleFrame();
                        opponent.pet.side = BattleData.SIDE_HOSTILE;
                        Central.battle.addPet(opponent.pet);
                     }
                  }
                  else if(opponentsTeam.indexOf(opponentId) >= 0)
                  {
                     teamBPost++;
                     swf.scaleX *= Data.BATTLE_CHAR_SCALE;
                     swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     if(this["enemyMc_" + teamBPost]["charMc"].numChildren == 0)
                     {
                        this["enemyMc_" + teamBPost]["charMc"].addChild(swf);
                     }
                     this["enemyMc_" + teamBPost].charID = opponentId;
                     this["enemyMc_" + teamBPost].visible = true;
                     this["enemyMc_" + teamBPost].char = opponent;
                     opponent.setCharMc(this["enemyMc_" + teamBPost]["charMc"]);
                     Central.battle.addEnemy(opponent);
                     if(opponent.pet)
                     {
                        petSwf = opponent.pet.getSwf();
                        petSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
                        petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        if(this["enemyPetMc_" + teamBPost]["charMc"].numChildren == 0)
                        {
                           this["enemyPetMc_" + teamBPost]["charMc"].addChild(petSwf);
                        }
                        this["enemyPetMc_" + teamBPost].visible = true;
                        opponent.pet.playStandby();
                        opponent.pet.restoreOriginalStatus();
                        opponent.pet.setCharMc(this["enemyPetMc_" + teamBPost]["charMc"]);
                        opponent.pet.updateBattleFrame();
                        opponent.pet.side = BattleData.SIDE_HOSTILE;
                        Central.battle.addPet(opponent.pet);
                     }
                  }
                  i++;
               }
            }
            else if(Central.main.PvpPlayerPlace == "private" || Central.main.PvpPlayerPlace == "PVE" || Boolean(Central.main.pvpSpectator) && Boolean(Central.main.PvpPlayerPlace == "battle"))
            {
               if(Central.main.pvpSpectator)
               {
                  selfTeam = teamA;
                  opponentsTeam = teamB;
               }
               else
               {
                  if(teamA.indexOf(charId) >= 0)
                  {
                     selfTeam = teamA;
                     opponentsTeam = teamB;
                  }
                  else if(teamB.indexOf(charId) >= 0)
                  {
                     selfTeam = teamB;
                     opponentsTeam = teamA;
                  }
                  swf = mainChar.getSwf();
                  j = 0;
                  for(; j < Central.main.PvpPVMode; j++)
                  {
                     if(selfTeam[j] == charId)
                     {
                        team = "A";
                        post = String(j);
                        swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                        swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        if(mainChar.pet)
                        {
                           petSwf = mainChar.pet.getSwf();
                           petSwf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                           petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        }
                        switch(post)
                        {
                           case "0":
                              setMainCharMc = "playerMc_1";
                              setMainPetMc = "playerPetMc";
                              break;
                           case "1":
                              setMainCharMc = "partyMc_1";
                              setMainPetMc = "partyPetMc1";
                              break;
                           case "2":
                              setMainCharMc = "partyMc_2";
                              setMainPetMc = "partyPetMc2";
                        }
                     }
                     if(opponentsTeam[j] != charId)
                     {
                        continue;
                     }
                     team = "B";
                     post = String(j);
                     swf.scaleX *= Data.BATTLE_CHAR_SCALE;
                     swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     if(mainChar.pet)
                     {
                        petSwf = mainChar.pet.getSwf();
                        petSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
                        petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                     }
                     switch(post)
                     {
                        case "0":
                           setMainCharMc = "enemyMc_1";
                           setMainPetMc = "enemyPetMc_1";
                           break;
                        case "1":
                           setMainCharMc = "enemyMc_2";
                           setMainPetMc = "enemyPetMc_2";
                           break;
                        case "2":
                           setMainCharMc = "enemyMc_3";
                           setMainPetMc = "enemyPetMc_3";
                     }
                  }
                  this[setMainCharMc].visible = true;
                  this[setMainCharMc]["charMc"].addChild(swf);
                  this.PvpCloseUpObj[setMainCharMc] = mainChar;
                  mainChar.setCharMc(this[setMainCharMc]["charMc"]);
                  Central.main.PvpMainCharMc = setMainCharMc;
                  mainChar.updateBattleFrame();
                  if(mainChar.pet)
                  {
                     this[setMainPetMc].visible = true;
                     this[setMainPetMc]["charMc"].addChild(petSwf);
                     mainChar.pet.playStandby();
                     mainChar.pet.setCharMc(this[setMainPetMc]["charMc"]);
                     mainChar.pet.updateBattleFrame();
                     Central.battle.addPet(mainChar.pet);
                  }
                  else
                  {
                     Out.debug("mainChar.pet :: ","oHHHHn oooo >> ");
                     this[setMainPetMc].visible = false;
                  }
               }
               i = 0;
               while(i < opponents.length)
               {
                  opponent = opponents[i];
                  opponentId = opponent.getData(DBCharacterData.ID);
                  opponent.restoreOriginalStatus();
                  opponent.isDead = false;
                  opponent.playStandby();
                  swf = new MovieClip();
                  swf = opponent.getSwf();
                  if(opponent.pet)
                  {
                     petSwf = opponent.pet.getSwf();
                  }
                  j = 0;
                  while(j < Central.main.PvpPVMode)
                  {
                     havePlayer = false;
                     if(selfTeam[j] == opponentId)
                     {
                        teamAPost = j;
                        swf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                        swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        charTeam = "A";
                        if(opponent.pet)
                        {
                           petSwf.scaleX *= -Data.BATTLE_CHAR_SCALE;
                           petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        }
                        switch(teamAPost)
                        {
                           case 0:
                              teamPostMc = "playerMc_1";
                              teamPetPostMc = "playerPetMc";
                              havePlayer = true;
                              break;
                           case 1:
                              teamPostMc = "partyMc_1";
                              teamPetPostMc = "partyPetMc1";
                              havePlayer = true;
                              break;
                           case 2:
                              teamPostMc = "partyMc_2";
                              teamPetPostMc = "partyPetMc2";
                              havePlayer = true;
                        }
                     }
                     if(opponentsTeam[j] == opponentId)
                     {
                        teamBPost = j;
                        swf.scaleX *= Data.BATTLE_CHAR_SCALE;
                        swf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        charTeam = "B";
                        if(opponent.pet)
                        {
                           petSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
                           petSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
                        }
                        switch(teamBPost)
                        {
                           case 0:
                              teamPostMc = "enemyMc_1";
                              teamPetPostMc = "enemyPetMc_1";
                              havePlayer = true;
                              break;
                           case 1:
                              teamPostMc = "enemyMc_2";
                              teamPetPostMc = "enemyPetMc_2";
                              havePlayer = true;
                              break;
                           case 2:
                              teamPostMc = "enemyMc_3";
                              teamPetPostMc = "enemyPetMc_3";
                              havePlayer = true;
                        }
                     }
                     if(havePlayer == true)
                     {
                        Out.debug("set teamBPost :: ","teamPostMc >> " + teamPostMc);
                        Out.debug("set teamBPost :: ","teamPetPostMc >> " + teamPetPostMc);
                        this[teamPostMc]["charMc"].addChild(swf);
                        this[teamPostMc].charID = opponentId;
                        this[teamPostMc].visible = true;
                        this[teamPostMc].char = opponent;
                        opponent.setCharMc(this[teamPostMc]["charMc"]);
                        this.PvpCloseUpObj[teamPostMc] = opponent;
                        if(charTeam == "A")
                        {
                           Central.battle.addParty(opponent);
                        }
                        else if(charTeam == "B")
                        {
                           Central.battle.addEnemy(opponent);
                        }
                        if(opponent.pet)
                        {
                           this[teamPetPostMc]["charMc"].addChild(petSwf);
                           this[teamPetPostMc].visible = true;
                           opponent.pet.playStandby();
                           opponent.pet.restoreOriginalStatus();
                           opponent.pet.setCharMc(this[teamPetPostMc]["charMc"]);
                           opponent.pet.updateBattleFrame();
                           opponent.pet.side = BattleData.SIDE_HOSTILE;
                           Central.battle.addPet(opponent.pet);
                        }
                     }
                     j++;
                  }
                  i++;
               }
            }
         }
         this.showTourneyStageTitle();
         Central.battle.showPvpWatchers();
         this.gotoBattleStart();
      }
      
      private function bakeWatcher(param1:MovieClip, param2:MovieClip, param3:*) : void
      {
         var frames:int = 0;
         var self:BattleDoc = null;
         var dodging:Boolean = false;
         var onFrame:Function = null;
         var outer:MovieClip = param1;
         var holder:MovieClip = param2;
         var watcher:* = param3;
         frames = 0;
         self = this;
         dodging = false;
         if(watcher != Central.main.getMainChar())
         {
            try
            {
               watcher.playAction("dodge",false);
               dodging = true;
            }
            catch(dodgeErr:Error)
            {
               dodging = false;
            }
         }
         onFrame = function(param1:Event):void
         {
            var r:Rectangle;
            var bmp:Bitmap;
            var bd:BitmapData = null;
            var m:Matrix = null;
            var e:Event = param1;
            if(outer.leaving)
            {
               outer.removeEventListener(Event.ENTER_FRAME,onFrame);
               return;
            }
            var _loc4_:int = int(frames + 1);
            frames = _loc4_;
            if(dodging)
            {
               if(frames < self.WATCHER_DODGE_FRAMES)
               {
                  return;
               }
               dodging = false;
               frames = 0;
               try
               {
                  watcher.playStandby();
               }
               catch(standErr:Error)
               {
               }
               return;
            }
            if(frames < 3)
            {
               return;
            }
            outer.removeEventListener(Event.ENTER_FRAME,onFrame);
            if(outer.parent == null || holder.parent != outer || Boolean(outer.leaving))
            {
               return;
            }
            r = holder.getBounds(outer);
            if(r.width < 1 || r.height < 1 || r.width > 2048 || r.height > 2048)
            {
               return;
            }
            bd = null;
            try
            {
               bd = new BitmapData(Math.ceil(r.width),Math.ceil(r.height),true,0);
               m = holder.transform.matrix.clone();
               m.translate(-r.x,-r.y);
               bd.draw(holder,m,null,null,null,true);
            }
            catch(drawErr:Error)
            {
               if(bd != null)
               {
                  bd.dispose();
               }
               Out.error("BattleDoc","bakeWatcher :: " + drawErr.message);
               return;
            }
            bmp = new Bitmap(bd,"auto",true);
            bmp.name = "watcherBmp";
            outer.watcherBmp = bmp;
            bmp.x = r.x;
            bmp.y = r.y;
            outer.addChildAt(bmp,outer.getChildIndex(holder));
            outer.removeChild(holder);
            if(watcher != Central.main.getMainChar())
            {
               self.stopWatcherTree(holder);
            }
            outer.addEventListener(Event.REMOVED_FROM_STAGE,function(param1:Event):void
            {
               outer.removeEventListener(Event.REMOVED_FROM_STAGE,arguments.callee);
               bd.dispose();
            });
         };
         outer.addEventListener(Event.ENTER_FRAME,onFrame);
      }
      
      public function removeSpectatorWatcher(param1:String) : void
      {
         var watcher:*;
         var bmp:Bitmap;
         var played:Boolean;
         var frames:int;
         var outer:MovieClip = null;
         var holder:MovieClip = null;
         var self:BattleDoc = null;
         var onFrame:Function = null;
         var slot:String = param1;
         outer = this.getChildByName("watcherMc_" + slot) as MovieClip;
         if(outer == null)
         {
            return;
         }
         outer.name = "watcherMcLeaving_" + slot;
         outer.leaving = true;
         holder = outer.watcherHolder as MovieClip;
         watcher = outer.watcher;
         bmp = outer.watcherBmp as Bitmap;
         self = this;
         played = false;
         if(holder != null && watcher != null && watcher != Central.main.getMainChar())
         {
            if(bmp != null && bmp.parent == outer)
            {
               outer.addChildAt(holder,outer.getChildIndex(bmp));
               outer.removeChild(bmp);
            }
            try
            {
               watcher.playAction("dodge",false);
               played = true;
            }
            catch(dodgeErr:Error)
            {
               played = false;
            }
         }
         if(!played)
         {
            if(outer.parent != null)
            {
               outer.parent.removeChild(outer);
            }
            return;
         }
         frames = 0;
         onFrame = function(param1:Event):void
         {
            if(++frames < self.WATCHER_DODGE_FRAMES)
            {
               return;
            }
            outer.removeEventListener(Event.ENTER_FRAME,onFrame);
            try
            {
               self.stopWatcherTree(holder);
            }
            catch(stopErr:Error)
            {
            }
            if(outer.parent != null)
            {
               outer.parent.removeChild(outer);
            }
         };
         outer.addEventListener(Event.ENTER_FRAME,onFrame);
      }
      
      private function watcherDepth() : int
      {
         var _loc1_:Array = ["bgHolder","playerMc_1","playerPetMc","partyMc_1","partyPetMc1","partyMc_2","partyPetMc2","enemyMc_1","enemyPetMc_1","enemyMc_2","enemyPetMc_2","enemyMc_3","enemyPetMc_3"];
         var _loc2_:int = -1;
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < _loc1_.length)
         {
            if(this[_loc1_[_loc3_]] != null && this[_loc1_[_loc3_]].parent == this)
            {
               _loc2_ = Math.max(_loc2_,this.getChildIndex(this[_loc1_[_loc3_]]));
            }
            _loc3_++;
         }
         return Math.min(this.numChildren,_loc2_ + 1);
      }
      
      private function stopWatcherTree(param1:DisplayObjectContainer) : void
      {
         var _loc2_:int = 0;
         if(param1 is MovieClip)
         {
            MovieClip(param1).stop();
         }
         _loc2_ = 0;
         while(_loc2_ < param1.numChildren)
         {
            if(param1.getChildAt(_loc2_) is DisplayObjectContainer)
            {
               this.stopWatcherTree(DisplayObjectContainer(param1.getChildAt(_loc2_)));
            }
            _loc2_++;
         }
      }
      
      private function showTourneyStageTitle() : void
      {
         var _loc1_:* = this.getChildByName("tourneyStageMc");
         if(_loc1_ != null)
         {
            this.removeChild(_loc1_);
         }
         var _loc2_:int = int(Central.main.pvpTourneyStage);
         if(Central.battle.type != Central.battle.TYPE_NETWORK || _loc2_ <= 0)
         {
            return;
         }
         var _loc3_:TextField = new TextField();
         _loc3_.name = "tourneyStageMc";
         _loc3_.defaultTextFormat = new TextFormat("Arial",24,16765514,true);
         _loc3_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_.selectable = false;
         _loc3_.mouseEnabled = false;
         _loc3_.text = String(Central.battle.tourneyStageName(_loc2_));
         _loc3_.filters = [new GlowFilter(0,1,4,4,8)];
         _loc3_.name = "tourneyStageTxt";
         var _loc4_:Sprite = new Sprite();
         _loc4_.name = "tourneyStageMc";
         _loc4_.mouseEnabled = false;
         _loc4_.mouseChildren = false;
         _loc3_.x = Data.GAME_WIDTH / 2 - _loc3_.width / 2;
         _loc3_.y = 20;
         _loc4_.addChild(_loc3_);
         this.addChild(_loc4_);
         this.strokeText(_loc3_,2);
      }
      
      private function strokeText(param1:TextField, param2:Number = 1.5) : void
      {
         var _loc7_:TextField = null;
         var _loc3_:DisplayObjectContainer = param1.parent;
         if(_loc3_ == null)
         {
            return;
         }
         var _loc4_:int = _loc3_.getChildIndex(param1);
         var _loc5_:Array = [[-1,-1],[0,-1],[1,-1],[-1,0],[1,0],[-1,1],[0,1],[1,1]];
         var _loc6_:int = 0;
         _loc6_ = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc7_ = new TextField();
            _loc7_.defaultTextFormat = param1.defaultTextFormat;
            _loc7_.autoSize = param1.autoSize;
            _loc7_.selectable = false;
            _loc7_.mouseEnabled = false;
            _loc7_.htmlText = param1.htmlText;
            _loc7_.setTextFormat(new TextFormat(null,null,0));
            _loc7_.x = param1.x + _loc5_[_loc6_][0] * param2;
            _loc7_.y = param1.y + _loc5_[_loc6_][1] * param2;
            _loc3_.addChildAt(_loc7_,_loc4_);
            _loc4_++;
            _loc6_++;
         }
      }
      
      public function addSpectatorWatcher(param1:*, param2:String = "center", param3:String = "") : void
      {
         var old:*;
         var outer:MovieClip;
         var holder:MovieClip;
         var watcherSwf:*;
         var body:Rectangle;
         var nameTxt:TextField;
         var statusHtml:String;
         var bounds:Rectangle = null;
         var title:TextField = null;
         var watcher:* = param1;
         var slot:String = param2;
         var status:String = param3;
         var slotRank:int = 0;
         var slotSide:int = 0;
         if(slot == "left" || slot == "right")
         {
            slotRank = 1;
         }
         else if(slot == "left2" || slot == "right2")
         {
            slotRank = 2;
         }
         else if(slot == "left3" || slot == "right3")
         {
            slotRank = 3;
         }
         else
         {
            slot = "center";
         }
         if(slotRank > 0)
         {
            slotSide = slot.indexOf("left") == 0 ? -1 : 1;
         }
         old = this.getChildByName("watcherMc_" + slot);
         if(old != null)
         {
            this.removeChild(old);
         }
         outer = new MovieClip();
         outer.name = "watcherMc_" + slot;
         holder = new MovieClip();
         outer.watcherHolder = holder;
         outer.watcher = watcher;
         watcherSwf = watcher.getSwf();
         watcherSwf.scaleX *= Data.BATTLE_CHAR_SCALE;
         watcherSwf.scaleY *= Data.BATTLE_CHAR_SCALE;
         holder.addChild(watcherSwf);
         holder.scaleX = this.WATCHER_SCALE;
         holder.scaleY = this.WATCHER_SCALE;
         outer.addChild(holder);
         outer.mouseEnabled = false;
         outer.mouseChildren = false;
         this.addChildAt(outer,this.watcherDepth());
         watcher.setCharMc(holder);
         watcher.playStandby();
         bounds = holder.getBounds(outer);
         body = bounds;
         try
         {
            if(watcher.getHitArea() != null)
            {
               body = watcher.getHitArea().getBounds(outer);
            }
         }
         catch(e:Error)
         {
            body = bounds;
         }
         holder.x -= body.x + body.width / 2;
         bounds = holder.getBounds(outer);
         outer.x = Data.GAME_WIDTH / 2 + slotSide * (slotRank * this.WATCHER_SIDE_OFFSET_X - 10);
         outer.y = slot == "center" ? 240 : 200;
         if(slot == "center")
         {
            title = new TextField();
            title.defaultTextFormat = new TextFormat("Arial",18,3050495,true);
            title.autoSize = TextFieldAutoSize.LEFT;
            title.selectable = false;
            title.mouseEnabled = false;
            title.text = "Organizer";
            title.filters = [new GlowFilter(6720,1,10,10,3)];
            title.x = -title.width / 2 + this.WATCHER_TITLE_NUDGE_X;
            title.y = bounds.top - title.height - 4;
            outer.addChild(title);
            this.strokeText(title);
         }
         nameTxt = new TextField();
         nameTxt.defaultTextFormat = new TextFormat("Arial",13,16777215,true);
         nameTxt.autoSize = TextFieldAutoSize.LEFT;
         nameTxt.selectable = false;
         nameTxt.mouseEnabled = false;
         statusHtml = "";
         if(status == "Winner")
         {
            statusHtml = " <font color=\"#33FF33\">[Winner]</font>";
         }
         else if(status == "Loser")
         {
            statusHtml = " <font color=\"#FF3333\">[Loser]</font>";
         }
         nameTxt.htmlText = String(watcher.getCharacterName()).split("<").join("&lt;") + statusHtml;
         nameTxt.filters = [new GlowFilter(0,1,3,3,6)];
         nameTxt.x = -nameTxt.width / 2;
         nameTxt.y = bounds.bottom + 2;
         outer.addChild(nameTxt);
         this.strokeText(nameTxt);
         if(watcher == Central.main.getMainChar())
         {
            Central.main.PvpMainCharMc = null;
         }
         this.bakeWatcher(outer,holder,watcher);
      }
      
      private function onBattleStart() : void
      {
         var _loc1_:int = 0;
         this["chatDisplayMc"].visible = false;
         this["scrollDisplayMc_1"].gotoAndStop(Timeline.IDLE);
         this["scrollDisplayMc_2"].gotoAndStop(Timeline.IDLE);
         this["scrollDisplayMc_3"].gotoAndStop(Timeline.IDLE);
         Central.main.PvpBattleType = "quickMatch";
         if(Central.battle.type == Central.battle.TYPE_NETWORK || Central.main.HitAi == true)
         {
            if(Central.main.PvpBattleType == "quickMatch")
            {
               this["scrollDisplayMc_1"].gotoAndStop(Timeline.SHOW);
            }
            else if(Central.main.PvpBattleType == "tournament")
            {
               this["scrollDisplayMc_1"].gotoAndStop(Timeline.SHOW);
            }
            else if(Central.main.PvpBattleType == "private")
            {
               _loc1_ = 1;
               while(_loc1_ <= Central.main.PvpPVMode)
               {
                  if(Central.main.PvpPRTeamA[_loc1_] == Central.main.getMainChar().getData(DBCharacterData.ID))
                  {
                     this["scrollDisplayMc_" + _loc1_].gotoAndStop(Timeline.SHOW);
                  }
                  if(Central.main.PvpPRTeamB[_loc1_] == Central.main.getMainChar().getData(DBCharacterData.ID))
                  {
                     this["scrollDisplayMc_" + _loc1_].gotoAndStop(Timeline.SHOW);
                  }
                  _loc1_++;
               }
            }
         }
         this["battleStartMc"].gotoAndPlay(2);
         Central.battle.onBattleStart();
      }
      
      private function onBattle() : void
      {
         this.stop();
         Central.battle.startBattle();
      }
      
      private function onWin() : void
      {
         this.stop();
         Central.battle.onShowBattleWin();
      }
      
      private function onPvPWin() : void
      {
         this.stop();
         Central.battle.onShowPvPBattleWin();
      }
      
      private function onPvPaiWin() : void
      {
         this.stop();
         Central.battle.onShowPvPaiBattleWin();
      }
      
      private function onPvPaiLose() : void
      {
         this.stop();
         Central.battle.onShowPvPaiBattleLose();
      }
      
      private function onPvPLose() : void
      {
         this.stop();
         Central.battle.onShowPvPBattleLose();
      }
      
      private function onPveWin() : void
      {
         this.stop();
         Central.battle.onShowPvEBattleWin();
      }
      
      public function addCloseup() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:* = undefined;
         var _loc7_:MovieClip = null;
         var _loc8_:* = undefined;
         var _loc9_:* = undefined;
         var _loc10_:MovieClip = null;
         var _loc11_:int = 0;
         if(Central.battle.type == Central.battle.TYPE_LOCAL || Central.battle.type == Central.battle.TYPE_NETWORK && (Central.main.PvpPlayerPost == "PVE" || Central.main.PvpPlayerPost == "quick" || Central.main.PvpPlayerPost == "tournament"))
         {
            this["battleStartMc"]["nameTxt"].text = Central.main.getMainChar().getCharacterName();
            GF.removeAllChild(this["battleStartMc"]["playerMc"]);
            _loc1_ = Central.main.getMainChar().getStaticFullBody();
            _loc1_.scaleX *= -1;
            _loc1_.x += _loc1_.width;
            this["battleStartMc"]["playerMc"].addChild(_loc1_);
            _loc2_ = Central.battle.enemyArr;
            _loc3_ = Central.battle.partyArr;
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               _loc6_ = _loc3_[_loc4_];
               _loc7_ = _loc6_.getStaticFullBody();
               _loc7_.scaleX *= -1;
               GF.removeAllChild(this["battleStartMc"]["partyMc" + (_loc4_ + 1)]);
               this["battleStartMc"]["partyMc" + (_loc4_ + 1)].addChild(_loc7_);
               _loc4_++;
            }
            _loc5_ = 0;
            while(_loc5_ < _loc2_.length)
            {
               _loc8_ = _loc2_[_loc5_];
               if(Boolean(_loc2_[_loc5_].limb) && _loc2_[_loc5_].limb > 1)
               {
                  if(_loc5_ == 0)
                  {
                     GF.removeAllChild(this["battleStartMc"]["enemyMc" + (_loc5_ + 1)]);
                     this["battleStartMc"]["enemyMc" + (_loc5_ + 1)].addChild(_loc8_.getStaticFullBody());
                  }
               }
               else
               {
                  GF.removeAllChild(this["battleStartMc"]["enemyMc" + (_loc5_ + 1)]);
                  this["battleStartMc"]["enemyMc" + (_loc5_ + 1)].addChild(_loc8_.getStaticFullBody());
               }
               _loc5_++;
            }
         }
         else if(Central.battle.type == Central.battle.TYPE_NETWORK)
         {
            if(Central.main.PvpPlayerPlace == "private")
            {
               this["battleStartMc"]["nameTxt"].text = Central.main.getMainChar().getCharacterName();
               GF.removeAllChild(this["battleStartMc"]["playerMc_pvp"]);
               GF.removeAllChild(this["battleStartMc"]["partyMc1_pvp"]);
               GF.removeAllChild(this["battleStartMc"]["partyMc2_pvp"]);
               GF.removeAllChild(this["battleStartMc"]["enemyMc1"]);
               GF.removeAllChild(this["battleStartMc"]["enemyMc2"]);
               GF.removeAllChild(this["battleStartMc"]["enemyMc3"]);
               if(Central.main.PvpPlayerPlace == "private")
               {
                  _loc11_ = int(Central.main.PvpPVMode);
               }
               switch(_loc11_)
               {
                  case 3:
                     _loc9_ = this.PvpCloseUpObj["partyMc_2"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= -1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["partyMc2_pvp"].addChild(_loc10_);
                     _loc9_ = this.PvpCloseUpObj["enemyMc_3"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= 1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["enemyMc3"].addChild(_loc10_);
                  case 2:
                     _loc9_ = this.PvpCloseUpObj["partyMc_1"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= -1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["partyMc1_pvp"].addChild(_loc10_);
                     _loc9_ = this.PvpCloseUpObj["enemyMc_2"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= 1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["enemyMc2"].addChild(_loc10_);
                  case 1:
                     _loc9_ = this.PvpCloseUpObj["playerMc_1"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= -1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["playerMc_pvp"].addChild(_loc10_);
                     _loc9_ = this.PvpCloseUpObj["enemyMc_1"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= 1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["enemyMc1"].addChild(_loc10_);
               }
            }
            if(Central.main.PvpPlayerPlace == "tournament")
            {
               this["battleStartMc"]["nameTxt"].text = Central.main.getMainChar().getCharacterName();
               GF.removeAllChild(this["battleStartMc"]["playerMc_pvp"]);
               GF.removeAllChild(this["battleStartMc"]["partyMc1_pvp"]);
               GF.removeAllChild(this["battleStartMc"]["partyMc2_pvp"]);
               GF.removeAllChild(this["battleStartMc"]["enemyMc1"]);
               GF.removeAllChild(this["battleStartMc"]["enemyMc2"]);
               GF.removeAllChild(this["battleStartMc"]["enemyMc3"]);
               if(Central.main.PvpPlayerPlace == "private")
               {
                  _loc11_ = int(Central.main.PvpPVMode);
               }
               switch(_loc11_)
               {
                  case 3:
                     _loc9_ = this.PvpCloseUpObj["partyMc_2"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= -1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["partyMc2_pvp"].addChild(_loc10_);
                     _loc9_ = this.PvpCloseUpObj["enemyMc_3"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= 1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["enemyMc3"].addChild(_loc10_);
                  case 2:
                     _loc9_ = this.PvpCloseUpObj["partyMc_1"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= -1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["partyMc1_pvp"].addChild(_loc10_);
                     _loc9_ = this.PvpCloseUpObj["enemyMc_2"];
                     _loc10_ = new MovieClip();
                     _loc10_ = _loc9_.getStaticFullBody();
                     _loc10_.scaleX *= 1;
                     _loc10_.x += _loc10_.width;
                     this["battleStartMc"]["enemyMc2"].addChild(_loc10_);
                     break;
                  case 1:
               }
               _loc9_ = this.PvpCloseUpObj["playerMc_1"];
               _loc10_ = new MovieClip();
               _loc10_ = _loc9_.getStaticFullBody();
               _loc10_.scaleX *= -1;
               _loc10_.x += _loc10_.width;
               this["battleStartMc"]["playerMc_pvp"].addChild(_loc10_);
               _loc9_ = this.PvpCloseUpObj["enemyMc_1"];
               _loc10_ = new MovieClip();
               _loc10_ = _loc9_.getStaticFullBody();
               _loc10_.scaleX *= 1;
               _loc10_.x += _loc10_.width;
               this["battleStartMc"]["enemyMc1"].addChild(_loc10_);
            }
         }
      }
      
      public function addMainChar() : void
      {
         if(Central.main.pvpSpectator)
         {
            return;
         }
         if(Central.battle.type == Central.battle.TYPE_NETWORK && (Central.main.PvpMainCharMc == null || !(Central.main.PvpMainCharMc in this) || this[Central.main.PvpMainCharMc] == null))
         {
            return;
         }
         var _loc1_:* = Central.main.getMainChar();
         _loc1_.playStandby();
         var _loc2_:MovieClip = _loc1_.getSwf();
         _loc2_.scaleX *= -Data.BATTLE_CHAR_SCALE;
         _loc2_.scaleY *= Data.BATTLE_CHAR_SCALE;
         if(Central.battle.type == Central.battle.TYPE_LOCAL)
         {
            this["playerMc_1"]["charMc"].addChild(_loc2_);
         }
         else if(Central.battle.type == Central.battle.TYPE_NETWORK)
         {
            this[Central.main.PvpMainCharMc]["charMc"].addChild(_loc2_);
         }
      }
      
      public function isLevelHack(param1:*) : Boolean
      {
         return false;
      }
      
      private function onInitIsPartyCharacterHack(param1:*) : Boolean
      {
         if(this.isLevelHack(param1) || param1.getData(DBCharacterData.MAX_HP) > RankData.HP_LIMIT || param1.getData(DBCharacterData.MAX_CP) > RankData.CP_LIMIT || param1.getData("character_speed") > RankData.SPEED_LIMIT || param1.getData("character_wind") > RankData.WIND_LIMIT || param1.getData("character_lightning") > RankData.LIGHTNING_LIMIT || param1.getData("character_fire") > RankData.FIRE_LIMIT || param1.getData("character_water") > RankData.WATER_LIMIT || param1.getData("character_earth") > RankData.EARTH_LIMIT)
         {
            return true;
         }
         return false;
      }
      
      private function onInitIsMainCharacterHack(param1:*) : Boolean
      {
         if(this.isLevelHack(param1))
         {
            return true;
         }
         var _loc2_:int = param1.getData("character_wind") + param1.getData("character_lightning") + param1.getData("character_fire") + param1.getData("character_water") + param1.getData("character_earth");
         if(_loc2_ > param1.getData(DBCharacterData.LEVEL))
         {
            return true;
         }
         return false;
      }
      
      public function cancelRematchCountdown() : void
      {
         if(this["defeatBarTxt"] != null)
         {
            this["defeatBarTxt"].text = "0:00";
         }
         if(this.rematchTimer != null)
         {
            this.rematchTimer.stop();
            this.rematchTimer.removeEventListener(TimerEvent.TIMER,this.onRematchTimer);
            this.rematchTimer = null;
         }
      }
      
      public function startRematchCountdown(param1:int) : void
      {
         this.cancelRematchCountdown();
         this.rematchTimeLimit = param1;
         this.rematchRepeat = this.rematchTimeLimit;
         this.rematchTimer = new Timer(1000,this.rematchTimeLimit);
         this["defeatBarTxt"].text = "0:" + this.zeroPad(Math.max(this.rematchTimeLimit - 1,0),2);
         this.rematchTimer.addEventListener(TimerEvent.TIMER,this.onRematchTimer);
         this.rematchTimer.start();
      }
      
      public function onRematchTimer(param1:TimerEvent) : void
      {
         --this.rematchRepeat;
         switch(currentLabel)
         {
            case "pvp_win":
            case "pvp_win_2015a":
            case "pvp_lose":
            case "pvp_lose_2015a":
               if(this.rematchRepeat <= 0)
               {
                  this["defeatBarTxt"].text = "0:00";
                  Central.battle.pvpWinLossPanelTimedOut();
                  this["lbl_rematch_title"].text = Central.battle.getPvpWinLossPanelMessage();
                  Central.battle.disableButtonsOnRematchTimerCompleted();
                  break;
               }
               this["defeatBarTxt"].text = "0:" + this.zeroPad(Math.max(this.rematchRepeat - 1,0),2);
         }
      }
      
      public function zeroPad(param1:int, param2:int) : String
      {
         var _loc3_:String = "" + param1;
         while(_loc3_.length < param2)
         {
            _loc3_ = "0" + _loc3_;
         }
         return _loc3_;
      }
      
      internal function __setProp_chatDisplayMc_battle_mc_chat_5(param1:int) : *
      {
         if(this.chatDisplayMc != null && param1 >= 6 && param1 <= 122 && (this.__setPropDict[this.chatDisplayMc] == undefined || !(int(this.__setPropDict[this.chatDisplayMc]) >= 6 && int(this.__setPropDict[this.chatDisplayMc]) <= 122)))
         {
            this.__setPropDict[this.chatDisplayMc] = param1;
            try
            {
               this.chatDisplayMc["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            }
            this.chatDisplayMc.condenseWhite = false;
            this.chatDisplayMc.editable = false;
            this.chatDisplayMc.enabled = true;
            this.chatDisplayMc.horizontalScrollPolicy = "off";
            this.chatDisplayMc.htmlText = "";
            this.chatDisplayMc.maxChars = 0;
            this.chatDisplayMc.restrict = "";
            this.chatDisplayMc.text = "";
            this.chatDisplayMc.verticalScrollPolicy = "auto";
            this.chatDisplayMc.visible = false;
            this.chatDisplayMc.wordWrap = true;
            try
            {
               this.chatDisplayMc["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            }
         }
      }
      
      internal function __setProp_handler(param1:Object) : *
      {
         var _loc2_:int = currentFrame;
         if(this.__lastFrameProp == _loc2_)
         {
            return;
         }
         this.__lastFrameProp = _loc2_;
         this.__setProp_chatDisplayMc_battle_mc_chat_5(_loc2_);
      }
      
      internal function frame1() : *
      {
         this.onInit();
      }
      
      internal function frame7() : *
      {
         this.onBattleStart();
      }
      
      internal function frame65() : *
      {
         this.onBattle();
      }
      
      internal function frame72() : *
      {
         this.onWin();
      }
      
      internal function frame76() : *
      {
         this.onPvPWin();
      }
      
      internal function frame81() : *
      {
         this.onPvPWin();
      }
      
      internal function frame86() : *
      {
         this.onPvPLose();
      }
      
      internal function frame91() : *
      {
         this.onPvPLose();
      }
      
      internal function frame96() : *
      {
         this.onPvPaiWin();
      }
      
      internal function frame101() : *
      {
         this.onPvPaiLose();
      }
      
      internal function frame106() : *
      {
         this.onClanResult();
      }
      
      internal function frame112() : *
      {
         this.onPveWin();
      }
      
      internal function frame123() : *
      {
         this.stop();
      }
   }
}

