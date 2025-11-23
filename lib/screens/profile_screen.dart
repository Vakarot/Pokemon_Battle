import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../controllers/auth_controller.dart';
import '../services/profile_picture_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.shade900,
            Colors.blue.shade900,
            Colors.teal.shade900,
          ],
        ),
      ),
      child: SafeArea(
        child: Consumer<AuthController>(
          builder: (context, authController, _) {
            final user = authController.currentUser;

            if (user == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_off, size: 64, color: Colors.white54),
                    SizedBox(height: 16),
                    Text(
                      'No user logged in',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildProfileCard(user, context),
                  const SizedBox(height: 24),
                  _buildStatsCard(user),
                  const SizedBox(height: 24),
                  _buildAchievementsCard(user),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Text(
      'PROFIL SAYA',
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: 1,
        shadows: [
          Shadow(
            blurRadius: 10.0,
            color: Colors.black.withOpacity(0.5),
            offset: const Offset(2, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(user, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _showChangePhotoDialog(context, user),
            child: Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade400, Colors.blue.shade400],
                    ),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                    image:
                        user.profilePicturePath != null
                            ? DecorationImage(
                              image: FileImage(File(user.profilePicturePath!)),
                              fit: BoxFit.cover,
                            )
                            : null,
                  ),
                  child:
                      user.profilePicturePath == null
                          ? Icon(Icons.person, size: 60, color: Colors.white)
                          : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.cyan,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            user.username,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          _buildLevelBadge(user),
          const SizedBox(height: 24),
          _buildInfoRow(Icons.email, 'Email', '${user.username}@pokemon.com'),
          _buildInfoRow(
            Icons.calendar_today,
            'Bergabung',
            _formatDate(user.createdAt),
          ),
          _buildInfoRow(
            Icons.catching_pokemon,
            'Pokemon Collected',
            '${user.collectedPokemonIds.length} / 151',
          ),
        ],
      ),
    );
  }

  void _showChangePhotoDialog(BuildContext context, user) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFF1a1a2e),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.cyan.withOpacity(0.3), width: 2),
            ),
            title: Row(
              children: [
                Icon(Icons.camera_alt, color: Colors.cyan),
                SizedBox(width: 12),
                Text('Change Photo', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPhotoOption(
                  context,
                  Icons.photo_library,
                  'Choose from Gallery',
                  Colors.blue,
                  () async {
                    Navigator.pop(context);
                    await _pickFromGallery(context, user);
                  },
                ),
                SizedBox(height: 12),
                _buildPhotoOption(
                  context,
                  Icons.camera_alt,
                  'Take Photo',
                  Colors.green,
                  () async {
                    Navigator.pop(context);
                    await _pickFromCamera(context, user);
                  },
                ),
                if (user.profilePicturePath != null) ...[
                  SizedBox(height: 12),
                  _buildPhotoOption(
                    context,
                    Icons.delete,
                    'Remove Photo',
                    Colors.red,
                    () async {
                      Navigator.pop(context);
                      await _removePhoto(context, user);
                    },
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
    );
  }

  Widget _buildPhotoOption(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromGallery(BuildContext context, user) async {
    final imageFile = await ProfilePictureService.pickFromGallery();
    if (imageFile != null) {
      final savedPath = await ProfilePictureService.saveImage(
        imageFile,
        user.username,
      );
      if (savedPath != null) {
        user.profilePicturePath = savedPath;
        await user.save();
        context.read<AuthController>().refreshUser();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Profile picture updated!'),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _pickFromCamera(BuildContext context, user) async {
    final imageFile = await ProfilePictureService.pickFromCamera();
    if (imageFile != null) {
      final savedPath = await ProfilePictureService.saveImage(
        imageFile,
        user.username,
      );
      if (savedPath != null) {
        user.profilePicturePath = savedPath;
        await user.save();
        context.read<AuthController>().refreshUser();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Profile picture updated!'),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _removePhoto(BuildContext context, user) async {
    await ProfilePictureService.deleteImage(user.profilePicturePath);
    user.profilePicturePath = null;
    await user.save();
    context.read<AuthController>().refreshUser();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Profile picture removed!'),
          ],
        ),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Widget _buildLevelBadge(user) {
    final level = _calculateLevel(user.totalBattles);
    final rank = _getRank(user.winRate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade700, Colors.yellow.shade600],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withOpacity(0.5),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: Colors.white, size: 20),
          const SizedBox(width: 6),
          Text(
            'Level $level - $rank',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STATISTIK PERMAINAN',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getWinRateColor(user.winRate).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getWinRateColor(user.winRate),
                    width: 2,
                  ),
                ),
                child: Text(
                  '${user.winRate.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Win Rate',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Menang',
                  user.wins.toString(),
                  Icons.emoji_events,
                  Colors.green,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Kalah',
                  user.losses.toString(),
                  Icons.cancel,
                  Colors.red,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Total',
                  user.totalBattles.toString(),
                  Icons.sports_kabaddi,
                  Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildProgressBar(user),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }

  Widget _buildProgressBar(user) {
    final level = _calculateLevel(user.totalBattles);
    final nextLevel = level + 1;
    final currentXP = user.totalBattles % 10;
    final neededXP = 10;
    final progress = currentXP / neededXP;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress ke Level $nextLevel',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$currentXP / $neededXP battles',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan),
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsCard(user) {
    final achievements = _getAchievements(user);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ACHIEVEMENTS',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                achievements.map((achievement) {
                  return _buildAchievementBadge(
                    achievement['icon'] as IconData,
                    achievement['title'] as String,
                    achievement['unlocked'] as bool,
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(IconData icon, String title, bool unlocked) {
    return Container(
      width: 80,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            unlocked
                ? Colors.amber.withOpacity(0.2)
                : Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              unlocked
                  ? Colors.amber.withOpacity(0.5)
                  : Colors.grey.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: unlocked ? Colors.amber : Colors.grey, size: 32),
          SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: unlocked ? Colors.white : Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  String _formatDate(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  int _calculateLevel(int totalBattles) {
    return (totalBattles / 10).floor() + 1;
  }

  String _getRank(double winRate) {
    if (winRate >= 80) return 'Master';
    if (winRate >= 70) return 'Expert';
    if (winRate >= 60) return 'Advanced';
    if (winRate >= 50) return 'Intermediate';
    if (winRate >= 40) return 'Beginner';
    return 'Novice';
  }

  Color _getWinRateColor(double winRate) {
    if (winRate >= 70) return Colors.green;
    if (winRate >= 50) return Colors.orange;
    return Colors.red;
  }

  List<Map<String, dynamic>> _getAchievements(user) {
    return [
      {
        'icon': Icons.military_tech,
        'title': 'First Win',
        'unlocked': user.wins >= 1,
      },
      {
        'icon': Icons.emoji_events,
        'title': '10 Wins',
        'unlocked': user.wins >= 10,
      },
      {
        'icon': Icons.star,
        'title': '50 Battles',
        'unlocked': user.totalBattles >= 50,
      },
      {
        'icon': Icons.workspace_premium,
        'title': 'Win Streak',
        'unlocked': user.wins >= 5 && user.losses == 0,
      },
    ];
  }
}
