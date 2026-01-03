import 'package:alarm/utils/colors.dart';
import 'package:alarm/utils/dimensions.dart';
import 'package:alarm/widgets/custom_appbar.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: 'Project Information',
        titleColor: Colors.white,
        backgroundColor: AppColors.primary5,
      ),
      backgroundColor: AppColors.primary2,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Dimensions.width20,
            Dimensions.height20,
            Dimensions.width20,
            Dimensions.height20+Dimensions.height50*2.5
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  padding: EdgeInsets.all(Dimensions.width20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary5.withOpacity(0.1),
                    border: Border.all(
                      color: AppColors.primary5.withOpacity(0.3),
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    Icons.security,
                    size: Dimensions.iconSize30*3,
                    color: AppColors.primary5,
                  ),
                ),
              ),
              SizedBox(height: Dimensions.height30),

              _buildInfoCard(
                icon: Icons.assignment,
                iconColor: Colors.blue,
                title: 'Project Title',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Building and Construction Of an Intruder Based Alarm System',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Dimensions.font16,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: Dimensions.height20),

              _buildInfoCard(
                icon: Icons.people,
                iconColor: Colors.green,
                title: 'Project Team',
                content: Column(
                  children: [
                    _buildTeamMember(
                      name: 'Olasomi Peter Olalekan',
                      matricNo: '2005003087',
                      icon: Icons.person,
                    ),
                    SizedBox(height: Dimensions.height15),
                    _buildTeamMember(
                      name: 'Olorunfemi Wale Johnson',
                      matricNo: '1905003106',
                      icon: Icons.person,
                    ),
                    SizedBox(height: Dimensions.height15),
                    _buildTeamMember(
                      name: 'Oshin Adebiyi Olubusayo',
                      matricNo: '2005003094',
                      icon: Icons.person,
                    ),
                  ],
                ),
              ),
              SizedBox(height: Dimensions.height20),

              _buildInfoCard(
                icon: Icons.school,
                iconColor: Colors.orange,
                title: 'Project Supervisor',
                content: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(Dimensions.width10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_pin,
                        color: Colors.white,
                        size: Dimensions.iconSize30,
                      ),
                    ),
                    SizedBox(width: Dimensions.width15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. Adebanji B.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: Dimensions.font18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Academic Supervisor',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: Dimensions.font12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: Dimensions.height20),

              // Project Stats
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.lightbulb_outline,
                      label: 'Innovation',
                      value: 'IoT Based',
                      color: Colors.amber,
                    ),
                  ),
                  SizedBox(width: Dimensions.width15),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.security,
                      label: 'Security',
                      value: 'Real-time',
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Dimensions.height30),

              // Footer
              Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.width20,
                    vertical: Dimensions.height15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary5.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Dimensions.radius15),
                    border: Border.all(
                      color: AppColors.primary5.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: Dimensions.iconSize16,
                        color: AppColors.primary5,
                      ),
                      SizedBox(width: Dimensions.width10),
                      Text(
                        '2024/2025 Academic Session',
                        style: TextStyle(
                          color: AppColors.primary5,
                          fontSize: Dimensions.font14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: Dimensions.height20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget content,
  }) {
    return Container(
      padding: EdgeInsets.all(Dimensions.width20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radius15),
        gradient: LinearGradient(
          colors: [
            AppColors.primary6,
            AppColors.primary6.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary5.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(Dimensions.width10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(Dimensions.radius10),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: Dimensions.iconSize24,
                ),
              ),
              SizedBox(width: Dimensions.width15),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: Dimensions.font20,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          SizedBox(height: Dimensions.height15),
          Container(
            width: double.infinity,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          SizedBox(height: Dimensions.height15),
          content,
        ],
      ),
    );
  }

  Widget _buildTeamMember({
    required String name,
    required String matricNo,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(Dimensions.width15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(Dimensions.radius10),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Dimensions.width10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: Dimensions.iconSize20,
            ),
          ),
          SizedBox(width: Dimensions.width15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: Dimensions.font15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Matric: $matricNo',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: Dimensions.font12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.verified,
            color: Colors.green.shade300,
            size: Dimensions.iconSize20,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(Dimensions.width15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Dimensions.radius15),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: Dimensions.iconSize30,
          ),
          SizedBox(height: Dimensions.height10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: Dimensions.font16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: Dimensions.font12,
            ),
          ),
        ],
      ),
    );
  }
}