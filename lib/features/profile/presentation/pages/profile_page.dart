import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/settings/presentation/bloc/locale_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Пользователь',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    'user@example.com',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Язык приложения',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            BlocBuilder<LocaleCubit, Locale>(
              builder: (context, currentLocale) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: DropdownButton<Locale>(
                      value: currentLocale,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: [
                        DropdownMenuItem<Locale>(
                          value: Locale('ru'),
                          child: Row(
                            children: [
                              if (currentLocale.languageCode == 'ru')
                                const Icon(Icons.check, size: 20),
                              if (currentLocale.languageCode == 'ru')
                                const SizedBox(width: 8),
                              const Text('Русский'),
                            ],
                          ),
                        ),
                        DropdownMenuItem<Locale>(
                          value: Locale('en'),
                          child: Row(
                            children: [
                              if (currentLocale.languageCode == 'en')
                                const Icon(Icons.check, size: 20),
                              if (currentLocale.languageCode == 'en')
                                const SizedBox(width: 8),
                              const Text('English'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (locale) {
                        if (locale != null) {
                          context.read<LocaleCubit>().setLocale(locale);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
