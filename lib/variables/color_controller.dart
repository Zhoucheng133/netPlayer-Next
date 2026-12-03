import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ColorController extends GetxController {

  // Preset accents, tuned for both light and dark surfaces.
  static const accents = [
    Color(0xff2196F3), // blue (default)
    Color(0xffce591b), // orange
    Color(0xff288054), // green
    Color(0xff8256bb), // violet
    Color(0xffbd4873), // rose
    Color(0xff197d85), // teal
  ];

  static const accentNames = [
    'accentBlue',
    'accentOrange',
    'accentGreen',
    'accentViolet',
    'accentRose',
    'accentTeal',
  ];

  static const Color _darkCanvas = Color(0xff19191b);
  static const Color _lightCanvas = Color(0xfffcfbfa);
  static const Color _darkPaper = Color(0xff232426);
  static const Color _darkLine = Color(0xff424144);
  static const Color _lightLine = Color(0xffe8e5e2);
  static const Color _darkInk = Color(0xfff3efea);
  static const Color _lightInk = Color(0xff29262a);
  static const Color _darkInkMuted = Color(0xffc2bdb9);
  static const Color _lightInkMuted = Color(0xff686369);

  static const int _selectedAlphaDark = 75;
  static const int _selectedAlphaLight = 40;

  RxInt accentIndex = 0.obs;
  Rx<Color> baseColor = accents[0].obs;
  Rx<Color> white=Colors.white.obs;
  Rx<Color> black=Colors.black.obs;
  RxBool darkMode = true.obs;
  RxBool autoDark=true.obs;

  ColorController(int? index, bool? dark, bool? auto){
    final safeIndex = index!=null && index>=0 && index<accents.length ? index : 0;
    accentIndex.value=safeIndex;
    baseColor.value=accents[safeIndex];
    darkMode.value=dark??false;
    autoDark.value=auto??true;
  }

  Color get accent => accents[accentIndex.value];

  static int closestAccentIndex(Color color){
    int bestIndex=0;
    double bestDistance=double.infinity;
    for(int i=0; i<accents.length; i++){
      final candidate=accents[i];
      final dr=candidate.r-color.r;
      final dg=candidate.g-color.g;
      final db=candidate.b-color.b;
      final distance=dr*dr+dg*dg+db*db;
      if(distance<bestDistance){
        bestDistance=distance;
        bestIndex=i;
      }
    }
    return bestIndex;
  }

  void setAccent(int index){
    if(index<0 || index>=accents.length) return;
    accentIndex.value=index;
    baseColor.value=accents[index];
    SharedPreferences.getInstance().then((prefs)=>prefs.setInt('accentIndex', index));
  }

  void autoDarkMode(bool dark){
    if(autoDark.value){
      darkMode.value=dark;
    }
  }

  void darkModePanel(BuildContext context){

    bool tmpDarkMode=darkMode.value;
    bool tmpAutoDark=autoDark.value;

    showDialog(
      context: context, 
      builder: (context)=>AlertDialog(
        title: Text('darkMode'.tr),
        content: SizedBox(
          width: 200,
          child: Obx(()=>
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 150,
                      child: Text('followSystem'.tr)
                    ),
                    const SizedBox(width: 10,),
                    Expanded(child: Container(height: 10,)),
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: accentColor(),
                        splashRadius: 0,
                        value: autoDark.value, 
                        onChanged: (val) async {
                          autoDark.value=val;
                          if(val){
                            final Brightness brightness = MediaQuery.of(context).platformBrightness;
                            if(brightness == Brightness.dark){
                              darkMode.value=true;
                            }else{
                              darkMode.value=false;
                            }
                          }
                        }
                      ),
                    )
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 150,
                      child: Text('enableDark'.tr)
                    ),
                    const SizedBox(width: 10,),
                    Expanded(child: Container(height: 10,)),
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: accentColor(),
                        splashRadius: 0,
                        value: darkMode.value, 
                        onChanged: autoDark.value ? null : (val) async {
                          darkMode.value=val;
                        }
                      ),
                    )
                  ],
                ),
              ],
            )
          ),
        ),
        actions: [
          TextButton(
            onPressed: (){
              Navigator.pop(context);
              darkMode.value=tmpDarkMode;
              autoDark.value=tmpAutoDark;
            }, 
            child: Text('cancel'.tr)
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final prefs=await SharedPreferences.getInstance();
              prefs.setBool('darkMode', darkMode.value);
              prefs.setBool('autoDark', autoDark.value);
            }, 
            child: Text('ok'.tr)
          )
        ],
      )
    );
  }

  Color backgroundColor(){
    return Color.alphaBlend(
      accent.withAlpha(darkMode.value ? 6 : 9),
      darkMode.value ? _darkCanvas : _lightCanvas,
    );
  }

  Color color2(){
    return darkMode.value ? _darkPaper : Colors.white;
  }

  Color selectedColor(){
    return Color.alphaBlend(
      accent.withAlpha(darkMode.value ? _selectedAlphaDark : _selectedAlphaLight),
      color2(),
    );
  }

  Color color4(){
    return darkMode.value ? _darkLine : _lightLine;
  }

  Color accentColor(){
    return darkMode.value ? Color.lerp(accent, Colors.white, .48)! : accent;
  }

  ThemeData buildAppTheme(Brightness brightness){
    final dark = brightness==Brightness.dark;
    final paper = dark ? _darkPaper : Colors.white;
    final ink = dark ? _darkInk : _lightInk;
    final canvas = Color.alphaBlend(accent.withAlpha(dark ? 6 : 9), dark ? _darkCanvas : _lightCanvas);
    final line = dark ? _darkLine : _lightLine;
    final primary = dark ? Color.lerp(accent, Colors.white, .48)! : accent;
    final base = ColorScheme.fromSeed(seedColor: accent, brightness: brightness);
    final scheme = base.copyWith(
      primary: primary,
      onPrimary: dark ? const Color(0xff231e20) : Colors.white,
      surface: paper,
      surfaceContainerLowest: dark ? const Color(0xff202123) : Colors.white,
      surfaceContainerLow: canvas,
      surfaceContainer: Color.alphaBlend(accent.withAlpha(dark ? 18 : 13), paper),
      primaryContainer: Color.alphaBlend(
        accent.withAlpha(dark ? _selectedAlphaDark : _selectedAlphaLight),
        paper,
      ),
      onSurface: ink,
      onSurfaceVariant: dark ? _darkInkMuted : _lightInkMuted,
      outlineVariant: line,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'PuHui',
      brightness: brightness,
      colorScheme: scheme,
      textTheme: (dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme).apply(
        fontFamily: 'PuHui',
        bodyColor: ink,
        displayColor: ink,
      ),
      scaffoldBackgroundColor: canvas,
      dividerColor: line,
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 3,
      ),
    );
  }

}
