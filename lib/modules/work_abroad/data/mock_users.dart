import '../models/user_model.dart';

/// identifier = registrationCode
/// password  = phoneNumber OR email
final List<UserModel> mockUsers = [
  UserModel(
    id: 1,
    firstName: 'Ama',
    lastName: 'Mensah',
    email: 'ama.mensah@example.com',
    phoneNumber: '0241234567',
    registrationCode: 'IJ02826725', // ← updated format
    nationality: 'Ghanaian',
    gender: 'Female',
    profileImage: null,
    passportNumber: 'G1234567',
    passportExpiry: '2028-05-20',
    licenseClass: 'B',
  ),
  UserModel(
    id: 2,
    firstName: 'Kojo',
    lastName: 'Owusu',
    email: 'kojo.owusu@example.com',
    phoneNumber: '0559876543',
    registrationCode: 'IJ93847562', // ← updated format
    nationality: 'Ghanaian',
    gender: 'Male',
    profileImage: null,
    passportNumber: 'G7654321',
    passportExpiry: '2029-02-11',
    licenseClass: null,
  ),
  UserModel(
    id: 3,
    firstName: 'Efua',
    lastName: 'Boateng',
    email: 'efua.boateng@example.com',
    phoneNumber: '0205551111',
    registrationCode: 'IJ11223344', // ← updated format
    nationality: 'Ghanaian',
    gender: 'Female',
    profileImage: null,
    passportNumber: null,
    passportExpiry: null,
    licenseClass: 'A',
  ),
];
