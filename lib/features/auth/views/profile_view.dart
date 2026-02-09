import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/features/auth/data/auth_repo.dart';
import 'package:hungry/features/auth/data/profile_provider.dart';
import 'package:hungry/features/auth/data/user_model.dart';
import 'package:hungry/features/auth/views/login_view.dart';
import 'package:hungry/features/auth/widgets/custom_user_text_field.dart';
import 'package:hungry/shared/custom_text.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({super.key});

  @override
  ConsumerState<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  late TextEditingController visaController;
  AuthRepo authRepo = AuthRepo();
  UserModel? user;
  bool editProfile = false;
  bool isEditing = false;
  String oldVisaInfo = "";
  bool _isHovering = false;
  File? _selectedImage;
  bool _isUploadingImage = false;
  final ImagePicker _picker = ImagePicker();
  bool isGuest = false;

  @override
  void initState() {
    nameController = TextEditingController();
    emailController = TextEditingController();
    addressController = TextEditingController();
    visaController = TextEditingController();

    nameController.text = "";
    emailController.text = "";
    addressController.text = "";
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileDataProvider.notifier).autoLogin();
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    addressController.dispose();
    visaController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (!mounted || _isUploadingImage) return;

    // Show option to choose camera or gallery
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (pickedFile != null && mounted) {
      await _processImage(File(pickedFile.path));
    }
  }

  Future<void> _pickImageFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (pickedFile != null && mounted) {
      await _processImage(File(pickedFile.path));
    }
  }

  Future<void> _processImage(File image) async {
    setState(() {
      _selectedImage = image;
    });

    await _uploadImage(image);
  }

  Future<void> _uploadImage(File image) async {
    if (!mounted) return;

    setState(() {
      _isUploadingImage = true;
    });

    try {
      // Upload the image using your AuthRepo with Dio
      final newImageUrl = await authRepo.uploadProfileImage(image);

      if (mounted) {
        setState(() {
          user?.image = newImageUrl;
          _selectedImage = null;
          _isUploadingImage = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture updated successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload image: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Widget _buildProfileImage() {
    // Determine which image to show
    ImageProvider imageProvider;

    if (_selectedImage != null) {
      // Show selected image while uploading
      imageProvider = FileImage(_selectedImage!);
    } else if (user?.image != null && user!.image!.isNotEmpty) {
      // Show existing profile image
      imageProvider = NetworkImage(user!.image!);
    } else {
      // Show default image
      imageProvider = const AssetImage('assets/icon/profile_pic.jpg');
    }

    return MouseRegion(
      onEnter: (_) {
        if (!_isUploadingImage) {
          setState(() => _isHovering = true);
        }
      },
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: _pickImage,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Profile Image Container with shimmer effect during upload
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isUploadingImage
                      ? AppColors.primaryColor.withOpacity(0.5)
                      : Colors.black,
                  width: _isUploadingImage ? 3 : 2,
                ),
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
                image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
                boxShadow: [
                  if (_isUploadingImage)
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: _isUploadingImage
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryColor,
                          ),
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : null,
            ),

            // Hover Overlay with Edit Icon
            if (_isHovering && !_isUploadingImage)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _isHovering ? 1 : 0,
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt, color: Colors.white, size: 30),
                      SizedBox(height: 4),
                      Text(
                        'Change Photo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Facebook-style Edit Button (Small Camera Icon)
            if (!_isUploadingImage)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              await authRepo.logout();
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginView()),
                (route) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _handleVisaDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete'),
        content: const Text('Are you sure you want to Delete Visa Info?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                visaController.text = "";
                //_saveEdit();
              });
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileDataProvider);
    if (profileState.user != null) {
      nameController.text = profileState.user!.name;
      emailController.text = profileState.user!.email;
      addressController.text = profileState.user!.address ?? "";
      visaController.text = profileState.user!.visa ?? "";
    }
    return RefreshIndicator(
      displacement: 70,
      backgroundColor: AppColors.primaryColor,
      color: Colors.white,
      onRefresh: () async {
        ref.invalidate(profileDataProvider);
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              color: Colors.black,
            ),
            title: const Text(
              'Profile',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.settings_outlined),
                color: Colors.black,
              ),
            ],
          ),
          body: Stack(
            children: [
              (profileState.isGuest)
                  ? GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (ctx) => LoginView()),
                        );
                      },
                      child: Center(
                        child: Container(
                          height: 100,
                          width: 150,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(
                            child: Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: SingleChildScrollView(
                        child: Skeletonizer(
                          enabled: profileState.isLoading,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Gap(20),
                              _buildProfileImage(),
                              if (_isUploadingImage) ...[
                                const Gap(10),
                                Text(
                                  'Uploading...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                              const Gap(30),
                              CustomUserTextField(
                                label: 'Name',
                                controller: nameController,
                              ),
                              const Gap(20),
                              CustomUserTextField(
                                label: 'Email',
                                controller: emailController,
                              ),
                              const Gap(20),
                              CustomUserTextField(
                                label: 'Address',
                                controller: addressController,
                              ),
                              const Gap(30),
                              const Divider(color: Colors.grey, thickness: 1),
                              const Gap(20),
                              _buildPaymentCard(),
                              const Gap(80),
                              _buildBottomActions(),
                            ],
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCard() {
    final profileState = ref.watch(profileDataProvider);
    if (isEditing ||
        profileState.user?.visa == null ||
        profileState.user?.visa == "") {
      return CustomUserTextField(
        label: 'ADD VISA NUMBER',

        controller: visaController,
        textInputType: TextInputType.number,
      );
    } else {
      return GestureDetector(
        onTap: () {
          setState(() {
            isEditing = true;
            oldVisaInfo = profileState.user?.visa ?? '';
            visaController.text = profileState.user?.visa ?? '';
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfff3f4f6),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Image.asset(
                'assets/icon/visa_profile.jpg',
                width: 50,
                height: 30,
              ),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Debit card',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      profileState.user?.visa ?? '',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _handleVisaDelete,
                child: CustomText(
                  text: 'Delete',
                  color: Colors.black87,
                  weight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildBottomActions() {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Edit/Save Profile Button
          Expanded(
            child: Material(
              borderRadius: BorderRadius.circular(15),
              color: AppColors.primaryColor,
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () {
                  ref
                      .read(profileDataProvider.notifier)
                      .saveProfileData(
                        nameController.text.trim(),
                        emailController.text.trim(),
                        addressController.text.trim(),
                        visaController.text.trim(),
                      );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.pencil,
                        color: Colors.white,
                        size: 20,
                      ),
                      const Gap(10),
                      Text(
                        'Edit Profile',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Gap(20),
          // Logout Button
          Expanded(
            child: Material(
              borderRadius: BorderRadius.circular(15),
              color: Colors.white,
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: _handleLogout,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout,
                        color: AppColors.primaryColor,
                        size: 20,
                      ),
                      const Gap(10),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
