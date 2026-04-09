import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../utils/app_colors.dart';

class IconSelectionScreen extends StatefulWidget {
  final Function(IconData) onIconSelected;

  const IconSelectionScreen({Key? key, required this.onIconSelected}) : super(key: key);

  @override
  _IconSelectionScreenState createState() => _IconSelectionScreenState();
}

class _IconSelectionScreenState extends State<IconSelectionScreen> {
  // Liste complète des icônes
  late List<IconData> _allIcons;

  @override
  void initState() {
    super.initState();
    // Initialiser la liste complète des icônes
    // Le code de recherche a été supprimé, la liste entière est affichée.
    _allIcons = [
      // Icônes Material Design
      Icons.alarm, Icons.access_alarm, Icons.access_time, Icons.bed, Icons.coffee,
      Icons.shower, Icons.fastfood, Icons.local_dining, Icons.restaurant, Icons.lunch_dining,
      Icons.local_cafe, Icons.shopping_bag, Icons.shopping_cart, Icons.devices_other, Icons.lightbulb,
      Icons.lightbulb_outline, Icons.book, Icons.menu_book, Icons.newspaper, Icons.fitness_center,
      Icons.run_circle, Icons.directions_run, Icons.self_improvement, Icons.spa, Icons.brush,
      Icons.palette, Icons.ac_unit, Icons.umbrella, Icons.auto_stories, Icons.computer,
      Icons.laptop_chromebook, Icons.kitchen, Icons.outdoor_grill, Icons.pets, Icons.celebration,
      Icons.gamepad, Icons.sports_esports, Icons.school, Icons.work, Icons.music_note,
      Icons.audiotrack, Icons.movie, Icons.photo_camera, Icons.camera_alt, Icons.photo_library,
      Icons.directions_walk, Icons.directions_bike, Icons.drive_eta, Icons.flight, Icons.train,
      Icons.local_hospital, Icons.local_pharmacy, Icons.local_florist, Icons.local_grocery_store,
      Icons.attach_money, Icons.credit_card, Icons.notifications, Icons.email, Icons.phone,
      Icons.chat, Icons.mic, Icons.speaker, Icons.headset, Icons.watch,
      Icons.radio, Icons.tv, Icons.router, Icons.power, Icons.lock,
      Icons.vpn_key, Icons.security, Icons.fingerprint, Icons.camera, Icons.videocam,
      Icons.add_a_photo, Icons.map, Icons.location_on, Icons.navigation, Icons.public,
      Icons.language, Icons.wb_sunny, Icons.cloud, Icons.bolt, Icons.whatshot,
      Icons.star, Icons.favorite, Icons.sentiment_satisfied, Icons.sentiment_neutral, Icons.sentiment_dissatisfied,
      Icons.tag_faces, Icons.person, Icons.group, Icons.home, Icons.business,
      Icons.settings, Icons.tune, Icons.visibility, Icons.visibility_off, Icons.delete,
      Icons.edit, Icons.refresh, Icons.search, Icons.help, Icons.info,
      Icons.warning, Icons.error, Icons.check_circle, Icons.cancel, Icons.add,
      Icons.add_circle, Icons.remove, Icons.remove_circle, Icons.grade, Icons.star_border,
      Icons.star_half, Icons.thumb_up, Icons.thumb_down, Icons.share, Icons.reply,
      Icons.send, Icons.save, Icons.archive, Icons.folder, Icons.upload_file,

      // Icônes Font Awesome
      FontAwesomeIcons.solidHeart, FontAwesomeIcons.solidStar, FontAwesomeIcons.solidSmile,
      FontAwesomeIcons.solidFaceGrin, FontAwesomeIcons.solidKiss, FontAwesomeIcons.solidLaugh,
      FontAwesomeIcons.solidMeh, FontAwesomeIcons.solidFrown, FontAwesomeIcons.solidDizzy,
      FontAwesomeIcons.solidSurprise, FontAwesomeIcons.solidFlushed, FontAwesomeIcons.solidAngry,
      FontAwesomeIcons.solidTired, FontAwesomeIcons.solidSadTear, FontAwesomeIcons.solidGrimace,
      FontAwesomeIcons.solidGrinTears, FontAwesomeIcons.solidMehRollingEyes,
      FontAwesomeIcons.dumbbell, FontAwesomeIcons.personRunning, FontAwesomeIcons.bookOpen,
      FontAwesomeIcons.mugHot, FontAwesomeIcons.tooth, FontAwesomeIcons.shower,
      FontAwesomeIcons.utensils, FontAwesomeIcons.bed, FontAwesomeIcons.house,
      FontAwesomeIcons.briefcase, FontAwesomeIcons.laptop, FontAwesomeIcons.pencil,
      FontAwesomeIcons.moon, FontAwesomeIcons.sun, FontAwesomeIcons.cloud,
      FontAwesomeIcons.snowflake, FontAwesomeIcons.bell, FontAwesomeIcons.lightbulb,
      FontAwesomeIcons.plane, FontAwesomeIcons.car, FontAwesomeIcons.train,
      FontAwesomeIcons.bicycle, FontAwesomeIcons.bus, FontAwesomeIcons.walking,
      FontAwesomeIcons.music, FontAwesomeIcons.microphone, FontAwesomeIcons.film,
      FontAwesomeIcons.cameraRetro, FontAwesomeIcons.image, FontAwesomeIcons.headphones,
      FontAwesomeIcons.gamepad, FontAwesomeIcons.star, FontAwesomeIcons.heart,
      FontAwesomeIcons.map, FontAwesomeIcons.locationDot, FontAwesomeIcons.globe,
      FontAwesomeIcons.earthAmericas, FontAwesomeIcons.compass, FontAwesomeIcons.calendar,
      FontAwesomeIcons.lock, FontAwesomeIcons.key, FontAwesomeIcons.shield,
      FontAwesomeIcons.fingerprint, FontAwesomeIcons.powerOff, FontAwesomeIcons.batteryFull,
      FontAwesomeIcons.wifi, FontAwesomeIcons.volumeHigh, FontAwesomeIcons.trash,
      FontAwesomeIcons.download, FontAwesomeIcons.upload, FontAwesomeIcons.save,
      FontAwesomeIcons.shareFromSquare, FontAwesomeIcons.reply, FontAwesomeIcons.paperPlane,
      FontAwesomeIcons.envelope, FontAwesomeIcons.phone, FontAwesomeIcons.comment,
      FontAwesomeIcons.tag, FontAwesomeIcons.tags, FontAwesomeIcons.dollarSign,
      FontAwesomeIcons.creditCard, FontAwesomeIcons.user, FontAwesomeIcons.users,
      FontAwesomeIcons.gear, FontAwesomeIcons.filter, FontAwesomeIcons.circleQuestion,
      FontAwesomeIcons.circleInfo, FontAwesomeIcons.circleExclamation, FontAwesomeIcons.circleCheck,
      FontAwesomeIcons.ban, FontAwesomeIcons.plus, FontAwesomeIcons.minus,
      FontAwesomeIcons.squarePlus, FontAwesomeIcons.squareMinus, FontAwesomeIcons.magnifyingGlass,
      FontAwesomeIcons.arrowRight, FontAwesomeIcons.arrowLeft, FontAwesomeIcons.arrowUp,
      FontAwesomeIcons.arrowDown, FontAwesomeIcons.arrowRightFromBracket, FontAwesomeIcons.arrowRightToBracket,
      FontAwesomeIcons.penToSquare, FontAwesomeIcons.grip, FontAwesomeIcons.list,
      FontAwesomeIcons.trophy, FontAwesomeIcons.graduationCap, FontAwesomeIcons.briefcaseMedical,
      FontAwesomeIcons.burger, FontAwesomeIcons.pizzaSlice, FontAwesomeIcons.cookie,
      FontAwesomeIcons.seedling, FontAwesomeIcons.leaf, FontAwesomeIcons.umbrellaBeach,
      FontAwesomeIcons.planeUp, FontAwesomeIcons.rocket, FontAwesomeIcons.robot,
      FontAwesomeIcons.poo, FontAwesomeIcons.toilet, FontAwesomeIcons.bath,
      FontAwesomeIcons.handshake, FontAwesomeIcons.gift, FontAwesomeIcons.dice,
      FontAwesomeIcons.puzzlePiece, FontAwesomeIcons.lightbulb, FontAwesomeIcons.flask,
      FontAwesomeIcons.microscope, FontAwesomeIcons.atom, FontAwesomeIcons.virus,
      FontAwesomeIcons.brain, FontAwesomeIcons.dna, FontAwesomeIcons.ghost,
      FontAwesomeIcons.dragon, FontAwesomeIcons.crow, FontAwesomeIcons.cat,
      FontAwesomeIcons.dog, FontAwesomeIcons.fish, FontAwesomeIcons.spider,
      FontAwesomeIcons.frog, FontAwesomeIcons.shrimp, FontAwesomeIcons.carrot,
      FontAwesomeIcons.appleWhole, FontAwesomeIcons.burger, FontAwesomeIcons.hotdog,
      FontAwesomeIcons.pizzaSlice, FontAwesomeIcons.bacon, FontAwesomeIcons.egg,
      FontAwesomeIcons.cheese, FontAwesomeIcons.breadSlice, FontAwesomeIcons.cookieBite,
      FontAwesomeIcons.iceCream, FontAwesomeIcons.candyCane, FontAwesomeIcons.bottleWater,
      FontAwesomeIcons.glassWater, FontAwesomeIcons.whiskeyGlass, FontAwesomeIcons.martiniGlass,
      FontAwesomeIcons.champagneGlasses, FontAwesomeIcons.cocktail, FontAwesomeIcons.beerMugEmpty,
      FontAwesomeIcons.wineGlass, FontAwesomeIcons.coffee,
      FontAwesomeIcons.blender, FontAwesomeIcons.kitchenSet,
      FontAwesomeIcons.utensils, FontAwesomeIcons.bowlFood, FontAwesomeIcons.plateWheat,
      FontAwesomeIcons.spaghettiMonsterFlying, FontAwesomeIcons.bowlRice, FontAwesomeIcons.breadSlice,
      FontAwesomeIcons.hotdog, FontAwesomeIcons.pizzaSlice, FontAwesomeIcons.cookie,
      FontAwesomeIcons.cookieBite, FontAwesomeIcons.iceCream, FontAwesomeIcons.candyCane,
      FontAwesomeIcons.bed, FontAwesomeIcons.couch,
      FontAwesomeIcons.tv, FontAwesomeIcons.headphones, FontAwesomeIcons.gamepad,
      FontAwesomeIcons.keyboard, FontAwesomeIcons.computer, FontAwesomeIcons.print,
      FontAwesomeIcons.pen, FontAwesomeIcons.book, FontAwesomeIcons.penFancy,
      FontAwesomeIcons.bookJournalWhills, FontAwesomeIcons.bookAtlas, FontAwesomeIcons.bookSkull,
      FontAwesomeIcons.pencilRuler, FontAwesomeIcons.eraser, FontAwesomeIcons.highlighter,
      FontAwesomeIcons.magnifyingGlass, FontAwesomeIcons.magnifyingGlassPlus, FontAwesomeIcons.magnifyingGlassMinus,
      FontAwesomeIcons.camera, FontAwesomeIcons.video, FontAwesomeIcons.microphone,
      FontAwesomeIcons.music, FontAwesomeIcons.star, FontAwesomeIcons.heart,
      FontAwesomeIcons.house, FontAwesomeIcons.building, FontAwesomeIcons.tree,
      FontAwesomeIcons.mountain, FontAwesomeIcons.water, FontAwesomeIcons.seedling,
      FontAwesomeIcons.feather, FontAwesomeIcons.paw, FontAwesomeIcons.fish,
      FontAwesomeIcons.mosquito, FontAwesomeIcons.frog, FontAwesomeIcons.spider,
      FontAwesomeIcons.cow, FontAwesomeIcons.horse,
      FontAwesomeIcons.dog,
      FontAwesomeIcons.cat, FontAwesomeIcons.dove, FontAwesomeIcons.dragon,
      FontAwesomeIcons.crow, FontAwesomeIcons.ghost, FontAwesomeIcons.skull,
      FontAwesomeIcons.skullCrossbones, FontAwesomeIcons.moon, FontAwesomeIcons.sun,
      FontAwesomeIcons.star, FontAwesomeIcons.cloud, FontAwesomeIcons.bolt,
      FontAwesomeIcons.smog, FontAwesomeIcons.wind, FontAwesomeIcons.snowflake,
      FontAwesomeIcons.temperatureFull, FontAwesomeIcons.temperatureEmpty, FontAwesomeIcons.temperatureLow,
      FontAwesomeIcons.temperatureHigh, FontAwesomeIcons.droplet, FontAwesomeIcons.fire,
      FontAwesomeIcons.mountainSun, FontAwesomeIcons.cloudSun, FontAwesomeIcons.cloudMoon,
      FontAwesomeIcons.cloudShowersHeavy, FontAwesomeIcons.cloudRain, FontAwesomeIcons.cloudBolt,
    ];
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Sélectionner une icône', style: GoogleFonts.poppins(color: AppColors.white)),
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        // CORRIGÉ: Suppression de la barre de recherche
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        // CORRIGÉ: Affichage de la liste complète des icônes
        itemCount: _allIcons.length,
        itemBuilder: (context, index) {
          final icon = _allIcons[index];
          return GestureDetector(
            onTap: () {
              // Appeler la fonction de callback et fermer l'écran
              widget.onIconSelected(icon);
              Navigator.of(context).pop(icon);
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: (icon.fontFamily == 'FontAwesomeSolid' || icon.fontFamily == 'FontAwesomeBrands')
                    ? FaIcon(icon, size: 30, color: AppColors.white)
                    : Icon(icon, size: 30, color: AppColors.white),
              ),
            ),
          );
        },
      ),
    );
  }
}
