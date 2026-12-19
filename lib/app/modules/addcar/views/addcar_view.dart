import 'package:cars/app/core/components/bottoms/primary_button_component.dart';
import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/modules/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:cars/app/modules/addcar/controllers/addcar_controller.dart';
import 'package:cars/app/models/frombackend/carmodel.dart';

class AddcarView extends GetView<AddcarController> {
  AddcarView({Key? key}) : super(key: key);

  final _formKey = GlobalKey<FormState>();
  final _markController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _engineController = TextEditingController();
  final _selectedCarType = CarType.voiture.obs;
  final _selectedFuelType = FuelType.essence.obs;
  final _selectedTransmission = Transmission.manual.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          StringsAssetsConstants.addNewCar,
          style: TextStyles.titleSmall(context)
              .copyWith(color: MainColors.primaryColor),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w), // Use ScreenUtil for padding
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _markController,
                decoration: InputDecoration(
                  labelText: StringsAssetsConstants.brand,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return StringsAssetsConstants.requiredField;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h), // Use ScreenUtil for spacing
              TextFormField(
                controller: _modelController,
                decoration: InputDecoration(
                  labelText: StringsAssetsConstants.model,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return StringsAssetsConstants.requiredField;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),
              TextFormField(
                controller: _yearController,
                decoration: InputDecoration(
                  labelText: StringsAssetsConstants.year,
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return StringsAssetsConstants.requiredField;
                  }
                  final year = int.tryParse(value);
                  if (year == null ||
                      year < 1950 ||
                      year > DateTime.now().year + 1) {
                    return StringsAssetsConstants.invalidYear;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<CarType>(
                value: _selectedCarType.value,
                decoration: InputDecoration(
                  labelText: StringsAssetsConstants.car_type,
                ),
                items: CarType.values
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.displayName),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    _selectedCarType.value = value;
                  }
                },
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<FuelType>(
                value: _selectedFuelType.value,
                decoration: InputDecoration(
                  labelText: StringsAssetsConstants.fuel_type,
                ),
                items: FuelType.values
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.displayName),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    _selectedFuelType.value = value;
                  }
                },
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<Transmission>(
                value: _selectedTransmission.value,
                decoration: InputDecoration(
                  labelText: StringsAssetsConstants.transmission,
                ),
                items: Transmission.values
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.displayName),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    _selectedTransmission.value = value;
                  }
                },
              ),
              SizedBox(height: 16.h),
              TextFormField(
                controller: _engineController,
                decoration: InputDecoration(
                  labelText: StringsAssetsConstants.engine,
                ),
              ),
              SizedBox(height: 24.h),
              PrimaryButtonComponent(
                text: StringsAssetsConstants.save,
                onTap: () {
                  if (_formKey.currentState!.validate()) {
                    final newCar = Car(
                      clientid:
                          Get.find<UserController>().currentUser.value.id!,
                      mark: _markController.text,
                      model: _modelController.text,
                      year: int.parse(_yearController.text),
                      type: _selectedCarType.value,
                      energie: _selectedFuelType.value,
                      boiteVitesse: _selectedTransmission.value,
                      moteur: _engineController.text,
                    );

                    // Call the controller or API to save the car
                    controller.addCar(newCar);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
