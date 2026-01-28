import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/people_repository.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_selector_input.dart';
import 'package:app_conectados/widgets/custom_switch_input.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Person extends StatefulWidget {
  const Person({super.key, this.idPerson, required this.perfil});

  final String? idPerson;
  final String perfil;

  @override
  State<Person> createState() => _Persontate();
}

class _Persontate extends State<Person> {
  bool isLoading = false;

  final PeopleRepository repository = getIt.get();

  Future<void> _select() async {
    if (widget.idPerson?.isEmpty ?? true) return;
    try {
      await repository.selectId(widget.idPerson!);
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erro ao carregar o pessoa: e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _select();
  }

  @override
  void dispose() {
    super.dispose();
    repository.name.clear();
    repository.email.clear();
    repository.listGroupPermissions = [];
  }

  Future<void> _update(String? name) async {
    if (name?.isEmpty ?? true) return;
    setState(() {
      isLoading = true;
    });
    try {
      await repository.update(widget.idPerson!);
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Pessoa salva com sucesso!",
        backgroundColor: Colors.green,
        context: context,
      );
      context.go(Routes.peoplePath());
    } on PostgrestException {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Erro ao salvar pessoa",
        backgroundColor: Colors.red,
        context: context,
      );
    } catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Ocorreu um erro inesperado: ${e.toString()}",
        backgroundColor: Colors.red,
        context: context,
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = repository.name.text.isNotEmpty
        ? screenWidth * 0.7
        : screenWidth * 0.3;

    return Scaffold(
      appBar: AppBar(
        title: Text("Pessoa"),
        backgroundColor: Color(0x27002AFF),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            if (widget.perfil == 'true') {
              context.go(Routes.config);
            } else {
              context.go(Routes.peoplePath());
            }
          },
        ),
      ),
      body: Padding(
        padding: .only(left: 32, right: 32, top: 16),
        child: Column(
          crossAxisAlignment: .start,
          spacing: 16,
          children: [
            CustomTextInput(
              controller: repository.name,
              label: "Nome",
              padding: .zero,
            ),
            CustomTextInput(
              readOnly: true,
              controller: repository.email,
              label: "Email",
              padding: .zero,
            ),
            Padding(
              padding: const .only(left: 8),
              child: Text('Permissões', style: TextStyle(fontSize: 16)),
            ),
            CustomSelectorInput(
              padding: .zero,
              enabled: AuthProvider.instance.hasPermission(1004),
              value: repository.groupPermission,
              hint: Text("Selecione uma permissão"),
              isExpanded: true,
              items: repository.listGroupPermissions.map((Map option) {
                return DropdownMenuItem<String>(
                  value: option["id"],
                  child: Text(option["nome"]),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  repository.groupPermission = value!;
                });
              },
            ),
            Padding(
              padding: const .only(left: 8),
              child: Text('Status', style: TextStyle(fontSize: 16)),
            ),
            CustomSwitchInput(
              toolTip: widget.idPerson == AuthProvider.instance.userId.text
                  ? "Você não pode alterar o status de si mesmo"
                  : null,
              padding: .zero,
              value: repository.status.text == "A",
              enabled:
                  (AuthProvider.instance.hasPermission(1004) &&
                  widget.idPerson != AuthProvider.instance.userId.text),
              onChanged: (value) {
                setState(() {
                  repository.status.text = value ? "A" : "I";
                });
              },
            ),
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                width: buttonWidth,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () => _update(repository.name.text),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: .circular(8)),
                    backgroundColor: Colors.white.withOpacityValue(0.7),
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : const Text(
                          "Gravar",
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF2148C0),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
