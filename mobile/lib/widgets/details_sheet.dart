import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'common_widgets.dart';
import 'form_fields.dart';

class DetailsSheet extends StatefulWidget {
  const DetailsSheet({super.key});

  @override
  State<DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<DetailsSheet> {
  late final details = PersonalDetails(context.read<AuthViewModel>().user);

  Future<void> save() async {
    final ok = await context.read<AuthViewModel>().updateDetails(details);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Personal details', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            PersonalDetailsFields(details: details, onChanged: () => setState(() {})),
            const SizedBox(height: 20),
            ErrorText(auth.error),
            SizedBox(
              width: double.infinity,
              child: LoadingButton(
                label: 'Save',
                loading: auth.isLoading,
                onPressed: details.gender == null ? null : save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
