import 'package:accademicplanner/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'view/home_pageUI.dart';
import 'view/studio_pageUI.dart';
import 'view/nuovo_impegno_pageUI.dart';
import 'view/login_pageUI.dart';
import 'view/settings_pageUI.dart';
import 'theme/app_colors.dart';
import 'control/settings/theme_controller.dart';
import 'control/settings/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // grazie alla presenza di operazioni asincrone questo metodo garantisce che l'interfaccia grafica sia pronta

  // inizializza Firebase con le impostazioni specifiche per la piattaforma corrente (iOS/Android/Web)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final container = ProviderContainer();

  await container.read(notificationProvider).init(); //Caricamento del servizio di notifiche

  runApp(
      ProviderScope(
        child: MyApp(),
      ),
    );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,

      // TEMA CHIARO
      theme: ThemeData(
        brightness: Brightness.light,
        extensions: [AppThemeColors.light],
        scaffoldBackgroundColor: AppColors.sfondoChiaro,
        cardColor: AppColors.chiaroWidgetCard,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.chiaroTestoScuro),
          bodyMedium: TextStyle(color: AppColors.chiaroTestoGrigioScuro),
          titleSmall: TextStyle(color: AppColors.chiaroTestoGrigioMedio),
        ),
        dividerColor: AppColors.chiaroLineaDivisione,
      ),

      //TEMA SCURO
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        extensions: [AppThemeColors.dark],
        scaffoldBackgroundColor: AppColors.sfondoScuro,
        cardColor: AppColors.scuroWidgetCard,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.scuroTestoBianco),
          bodyMedium: TextStyle(color: AppColors.scuroTestoGrigioChiaro),
          titleSmall: TextStyle(color: AppColors.scuroTestoGrigioMedio),
        ),
        dividerColor: AppColors.scuroLineaDivisione,
      ),
    );
  }
}


class AuthWrapper extends ConsumerWidget {//questo widget utilizza uno StreamBuilder per verificare lo stato di accesso.
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref){
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot){
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const MainScreen();
        }
        return LoginPageUI();
      }
    );
  }
}

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});
  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _currentIndex = 0; // indice della pagina corrente

  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).extension<AppThemeColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      extendBody: true,
      body: Stack( // stack per sovrapporre i widget uno sopra l'altro (floating bar pulsanti etc..)
        children: [
          IndexedStack( // strato base
            index: _currentIndex,
            children: const [ // index 0, 1 in ordine di scrittura
              HomePageUI(),
              StudioPageUI(),
              SettingsPageUI(),
            ],
          ),
          // IndexedStack ci permette inoltre di cambiare pagina senza perdere dati (perché non ricarica la pagina da capo).

          Align( // floating bar
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30), // distanza dal "fondo" dello schermo
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 60,
                    width: 160, // Aumentata nuovamente la dimensione per posizionare adeguatamente le tre icone
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(30), // squadramento
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildNavItem(0, Icons.calendar_today, colors),
                        _buildNavItem(1, Icons.timer, colors),
                        _buildNavItem(2, Icons.settings_rounded, colors), // Aggiunta delle impostazioni
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // pulsante + staccato dalla bar visibile solo nella Home.
          // usando Positioned non sposta la barra di navigazione al centro , ma il bottone compare a destra se la condizione è rispettata.
          if (_currentIndex == 0)
            Positioned(
              bottom: 35,
              right: 25,
              child: FloatingActionButton(
                heroTag: 'addImpegnoBtn',
                backgroundColor: AppColors.purpleSfumatura,
                onPressed: () {
                  // resetta il form prima di aprirlo (altrimenti utilizzando il notifier rimaneva compilato con il vecchio impegno)
                  // per farlo usiamo un costrutto -> Consumer o passiamo i dati al costruttore
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NuovoImpegnoPageUI())
                  );
                },
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // metodo helper per creare le icone della barra di navigazione in modo pulito e ripetibile.
  Widget _buildNavItem(int index, IconData icon, AppThemeColors colors) {
    bool isSelected = _currentIndex == index;
    return IconButton(
      icon: Icon(icon),
      // se è la tab selezionata si collega di viola altrimenti rimane grigia
      color: isSelected
          ? AppColors.purpleSfumatura
          : colors.mutedText,
      onPressed: () => setState(() => _currentIndex = index), // cambia pagina
    );
  }
}