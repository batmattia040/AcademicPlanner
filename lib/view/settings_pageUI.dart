import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../control/settings/settings_controller.dart';
import 'edit_card_pageUI.dart';
import '../theme/app_colors.dart';
import '../control/settings/theme_controller.dart';
import 'security_page_ui.dart';

class SettingsPageUI extends ConsumerWidget {
  const SettingsPageUI({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsyncValue = ref.watch(userProfileProvider);
    final authController = ref.read(authControllerProvider);

    final isNotificationsEnabled = ref.watch(notificationsEnabledProvider);

    // Stato del Tema => "Chiaro o Scuro"
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final colors = theme.extension<AppThemeColors>()!;

    final textColor = colors.text;
    final subTextColor = colors.settingsSubtitle;
    final bColor = colors.background;
    final dividerColor = colors.divider;

    final sharedBoxDecoration = BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(15),
    );

    return Scaffold(
      backgroundColor: bColor,
      body: userAsyncValue.when(
        loading: () =>
        const Center(
            child: CircularProgressIndicator(color: AppColors.purpleSfumatura)),
        error: (err, stack) =>
            Center(child: Text(
                'Errore: $err', style: const TextStyle(color: Colors.red))),
        data: (userModel) {
          if (userModel == null) {
            return const Center(child: Text("Utente non loggato"));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Impostazioni",
                    style: TextStyle(fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: textColor)),

                //Card :)
                const SizedBox(height: 25),
                GestureDetector(
                  onTap: () =>
                      Navigator.push(context, MaterialPageRoute(
                          builder: (_) => EditCardPage(user: userModel))),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: sharedBoxDecoration,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                              color: Color(0x1A7B61FF), shape: BoxShape.circle),
                          child: const Icon(
                              Icons.school, color: AppColors.purpleSfumatura, size: 32),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(userModel.nome, style: TextStyle(
                                  color: textColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text("Matricola: ${userModel.matricola}",
                                  style: TextStyle(
                                      color: subTextColor, fontSize: 13)),
                              const SizedBox(height: 8),
                              Text(userModel.corso, style: const TextStyle(
                                  color: AppColors.purpleSfumatura,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: subTextColor,
                            size: 16),
                      ],
                    ),
                  ),
                ),

                //Sezione account con Modalità scura e notifiche
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: sharedBoxDecoration,
                  child: Column(
                    children: [
                      SwitchListTile(
                          secondary: const Icon(Icons.color_lens_outlined, color: AppColors.purpleSfumatura, size: 22),
                          title: Text("Modalità Scura", style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: textColor)),
                          subtitle: Text(
                              "Cambia Tema", style: TextStyle(
                              fontSize: 12, color: subTextColor)),
                          value: isDarkMode,
                          activeThumbColor: AppColors.purpleSfumatura,
                          onChanged: (val){
                            ref.read(themeProvider.notifier).toggleTheme(val);
                          }
                      ),

                      Divider(color: dividerColor,
                          thickness: 1,
                          indent: 10,
                          endIndent: 10),

                      SwitchListTile(
                          secondary: const Icon(
                              Icons.notifications_outlined, color: AppColors.purpleSfumatura, size: 22),
                          title: Text("Notifiche", style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: textColor)),
                          subtitle: Text(
                              "Avvisi sessioni", style: TextStyle(
                              fontSize: 12, color: subTextColor)),
                          value: isNotificationsEnabled,
                          activeThumbColor: AppColors.purpleSfumatura,
                          onChanged: (val){
                            ref.read(notificationsEnabledProvider.notifier).state = val;
                          }
                      ),
                    ],
                  ),
                ),

                //Blocco Sicurezza
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: sharedBoxDecoration,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.security,
                          color: AppColors.purpleSfumatura,
                          size: 22,
                        ),
                        title: Text(
                          "Sicurezza",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          "Password e protezione account",
                          style: TextStyle(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: subTextColor,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SecurityPageUI(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                GestureDetector(
                    onTap: () => authController.signOut(),
                    child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: sharedBoxDecoration,
                        alignment: Alignment.center,
                        child: const Text("Logout", style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold))
                    )
                ),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }
}
