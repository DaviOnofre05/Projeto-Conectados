import 'package:app_conectados/widgets/custom_date_picker.dart';
import 'package:app_conectados/widgets/custom_image_picker.dart';
import 'package:app_conectados/widgets/custom_selector_input.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';

class ItemPage extends StatefulWidget {
  const ItemPage({super.key});

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  int? selectedPlace;
  int? selectedUrgency;
  TextEditingController date = TextEditingController();

  List<Map<String, dynamic>> optionsPlace = [
    {"id": 1, "nome": "Banheiro"},
    {"id": 2, "nome": "Pupito"},
    {"id": 3, "nome": "Sala pastoral"},
  ];
  List<Map<String, dynamic>> urgencyLevel = [
    {"id": 1, "nome": "Urgente"},
    {"id": 2, "nome": "Normal"},
    {"id": 3, "nome": "Baixa"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0x27002AFF),
        title: Text("Novo Chamado"),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomSelectorInput(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                underline: SizedBox(),
                padding: EdgeInsets.all(8),
                value: selectedPlace,
                hint: Text("Selecione o local"),
                isExpanded: true,
                items: optionsPlace.map((Map<String, dynamic> option) {
                  return DropdownMenuItem<int>(
                    value: option["id"],
                    child: Text(option["nome"]),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedPlace = value!;
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Divider(),
              ),
              CustomSelectorInput(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                underline: SizedBox(),
                padding: EdgeInsets.all(8),
                value: selectedUrgency,
                hint: Text("Selecione a urgência"),
                isExpanded: true,
                items: urgencyLevel.map((Map<String, dynamic> option) {
                  return DropdownMenuItem<int>(
                    value: option["id"],
                    child: Text(option["nome"]),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedUrgency = value!;
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Divider(),
              ),
              CustomTextInput(
                label: "Observação",
                minLines: 3,
                maxLines: 15,
                maxLength: 500,
                onChanged: (value) {},
              ),
              CustomDatePicker(
                textAlign: TextAlign.left,
                label: "Quando aconteceu.",
                controller: date,
              ),
              CustomImagePicker()
            ],
          ),
        ),
      ),
    );
  }
}
