import '../models/bmu_user_model.dart';

/// ✅ Mock BMU Users (for YEA ID + Phone login)
final List<BmuUser> mockBmuUsers = [
  BmuUser(
    id: 1,
    yeaId: "YEA12345678",
    name: "Jermaine Laryea",
    phone: "0202761907",
    department: "ICT Department",
    role: "Field Supervisor",
    profileImage: "https://i.pravatar.cc/300?img=1",
    qrCode:
    "https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=BMU12345",
    logo: "assets/images/logo.png",
  ),
  BmuUser(
    id: 2,
    yeaId: "YEA87654321",
    name: "Sarah Johnson",
    phone: "0241234567",
    department: "Community Development",
    role: "Supervisor",
    profileImage: "https://i.pravatar.cc/300?img=2",
    qrCode:
    "https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=BMU67890",
    logo: "assets/images/logo.png",
  ),
  BmuUser(
    id: 3,
    yeaId: "YEA11223344",
    name: "Michael Smith",
    phone: "0269876543",
    department: "Sanitation Department",
    role: "Coordinator",
    profileImage: "https://i.pravatar.cc/300?img=3",
    qrCode:
    "https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=BMU54321",
    logo: "assets/images/logo.png",
  ),
];
