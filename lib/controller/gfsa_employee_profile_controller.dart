import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../model/gfsa_employee_profile.dart';
import 'gfsa_api_client.dart';
import 'profile_controller.dart';


class GfsaEmployeeProfileController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedSection = GfsaEmployeeProfileSection.personal.obs;
  final data = Rxn<GfsaEmployeeProfileData>();

  Future<void> loadProfileData() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final profileController = Get.find<ProfileController>();
      if ((profileController.profile.value.empID ?? '').trim().isEmpty ||
          profileController.profile.value.empID == 'null') {
        await profileController.apiGetProfile();
      }

      final profile = profileController.profile.value;
      final employeeId = profile.empID?.trim() ?? '';
      if (employeeId.isEmpty || employeeId == 'null') {
        errorMessage.value = 'Unable to load profile details'.tr;
        data.value = null;
        return;
      }

      final results = await Future.wait([
        _client.get(
          '/api/services/app/HREmployeeBasicData/GetHREmployeeBasicDataById',
          query: {'HREmployeeId': employeeId},
        ).then((response) => jsonDecode(response.body)),
        _client.get(
          '/api/services/app/HREmployeeBasicData/GetAllJobPositionService',
          query: {'Filter': employeeId},
        ).then((response) => jsonDecode(response.body)),
        _client.get(
          '/api/services/app/HREmployeeBasicData/GetAllBasicData',
          query: {'Filter': employeeId},
        ).then((response) => jsonDecode(response.body)),
      ]);

      data.value = _buildProfileData(
        profileController: profileController,
        basicByIdResponse: results[0],
        jobPositionResponse: results[1],
        basicDataResponse: results[2],
      );
    } catch (error) {
      debugPrint('GfsaEmployeeProfileController.loadProfileData.error.$error');
      errorMessage.value = 'Unable to load profile details'.tr;
      data.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  void switchSection(GfsaEmployeeProfileSection section) {
    selectedSection.value = section;
  }

  GfsaEmployeeProfileData _buildProfileData({
    required ProfileController profileController,
    Map<String, dynamic>? basicByIdResponse,
    Map<String, dynamic>? jobPositionResponse,
    Map<String, dynamic>? basicDataResponse,
  }) {
    final profile = profileController.profile.value;
    final basicMap = _extractPrimaryMap(basicByIdResponse);
    final qualificationsSource = _extractPrimaryList(basicDataResponse);
    final serviceSource = _extractPrimaryList(jobPositionResponse);

    return GfsaEmployeeProfileData(
      personalFields: {
        'Employee number'.tr: _firstValue([
          _readField(basicMap, const [
            'employeeNumber',
            'employeeCode',
            'empCode',
            'emp_Code',
          ]),
          profile.empCode,
          profile.empID,
        ]),
        'Name'.tr: _firstValue([
          _readField(basicMap, const [
            'employeeName',
            'name',
            'arabicName',
            'fullName',
          ]),
          profile.arabicName,
        ]),
        'Identity'.tr: _firstValue([
          _readField(basicMap, const [
            'nationalId',
            'identityNo',
            'civilId',
            'idNumber',
          ]),
          profile.empID,
        ]),
        'Gender'.tr: _firstValue([
          _readField(basicMap, const ['gender', 'sex']),
        ]),
        'Mobile'.tr: _firstValue([
          _readField(basicMap, const [
            'mobile',
            'mobileNo',
            'mobileNumber',
            'phoneNumber',
          ]),
          profile.mobile,
        ]),
        'Email'.tr: _firstValue([
          _readField(basicMap, const ['email', 'emailAddress', 'workEmail']),
          profile.email,
        ]),
        'Branch'.tr: _firstValue([
          _readField(basicMap, const ['branchName', 'branch', 'sectorName']),
          profile.branchName,
          profile.facility_Name,
        ]),
        'Nationality'.tr: _firstValue([
          _readField(basicMap, const [
            'nationality',
            'nationalityName',
            'natName',
          ]),
        ]),
        'Birth date'.tr: _formatDateValue(_firstValue([
          _readField(basicMap, const [
            'birthDate',
            'dateOfBirth',
            'birthDateGregorian',
          ]),
          _readField(basicMap, const ['birthDateHijri']),
        ])),
        'Marital status'.tr: _firstValue([
          _readField(basicMap, const [
            'maritalStatus',
            'socialStatus',
            'maritalStatusName',
          ]),
        ]),
      },
      jobFields: {
        'Department'.tr: _firstValue([
          _readField(
              basicMap, const ['department', 'depName', 'administrationName']),
          profile.depName,
        ]),
        'Section'.tr: _firstValue([
          _readField(
              basicMap, const ['section', 'sectionName', 'unitName', 'part']),
          profile.locationName,
        ]),
        'Job Title'.tr: _firstValue([
          _readField(basicMap, const ['jobTitle', 'job', 'positionName']),
          profile.job,
        ]),
        'Current role'.tr: _firstValue([
          _readField(basicMap, const [
            'actualJobTitle',
            'currentJobTitle',
            'practicingJobTitle',
            'functionalTitle',
          ]),
          profile.job,
        ]),
        'Basic Salary'.tr: _firstValue([
          _readField(basicMap, const ['basicSalary', 'salary', 'baseSalary']),
        ]),
        'Manager'.tr: _firstValue([
          _readField(
              basicMap, const ['manager', 'directManager', 'managerName']),
          profile.manager,
        ]),
        'Join date'.tr: _formatDateValue(_firstValue([
          _readField(basicMap, const [
            'joinDate',
            'hireDate',
            'workDate',
            'serviceStartDate',
          ]),
        ])),
      },
      qualifications: qualificationsSource
          .map((item) =>
              _buildQualificationRecord(Map<String, dynamic>.from(item)))
          .where((item) =>
              item.title != '-' ||
              item.specialization != '-' ||
              item.institution != '-')
          .toList(),
      serviceHistory: serviceSource
          .map((item) => _buildServiceRecord(Map<String, dynamic>.from(item)))
          .where((item) => item.positionName != '-')
          .toList(),
    );
  }

  GfsaQualificationRecord _buildQualificationRecord(Map<String, dynamic> json) {
    return GfsaQualificationRecord(
      title: _firstValue([
        _readField(
            json, const ['qualification', 'degree', 'qualificationName']),
      ]),
      specialization: _firstValue([
        _readField(json, const ['specialization', 'major', 'speciality']),
      ]),
      institution: _firstValue([
        _readField(json, const [
          'scientificEntity',
          'universityName',
          'institutionName',
          'instituteName',
        ]),
      ]),
      graduationDate: _formatDateValue(_firstValue([
        _readField(json, const [
          'graduationDateGregorian',
          'graduationDate',
          'dateOfGraduation',
        ]),
      ])),
      hijriGraduationDate: _formatDateValue(_firstValue([
        _readField(json, const ['graduationDateHijri', 'hijriGraduationDate']),
      ])),
    );
  }

  GfsaServiceRecord _buildServiceRecord(Map<String, dynamic> json) {
    return GfsaServiceRecord(
      positionName: _firstValue([
        _readField(json, const [
          'jobPositionName',
          'positionName',
          'jobTitle',
          'serviceName',
        ]),
      ]),
      startDate: _formatDateValue(_firstValue([
        _readField(json, const ['startDateGregorian', 'startDate', 'fromDate']),
      ])),
      endDate: _formatDateValue(_firstValue([
        _readField(json, const ['endDateGregorian', 'endDate', 'toDate']),
      ])),
      hijriStartDate: _formatDateValue(_firstValue([
        _readField(json, const ['startDateHijri', 'hijriStartDate']),
      ])),
      hijriEndDate: _formatDateValue(_firstValue([
        _readField(json, const ['endDateHijri', 'hijriEndDate']),
      ])),
      yearsOfExperience: _firstValue([
        _readField(json, const [
          'yearsOfExperience',
          'experienceYears',
          'serviceYears',
        ]),
      ]),
      decisionNumber: _firstValue([
        _readField(json, const ['decisionNumber', 'qararNumber', 'decisionNo']),
      ]),
      certificateLabel: _firstValue([
        _readField(json, const [
          'certificate',
          'certificateName',
          'experienceCertificate',
        ]),
      ]),
    );
  }

  Map<String, dynamic> _extractPrimaryMap(Map<String, dynamic>? response) {
    if (response == null) {
      return const {};
    }
    final result = response['result'] ?? response['Result'] ?? response;
    if (result is Map<String, dynamic>) {
      final items = result['items'] ?? result['Items'];
      if (items is List && items.isNotEmpty && items.first is Map) {
        return Map<String, dynamic>.from(items.first as Map);
      }
      return result;
    }
    if (result is List && result.isNotEmpty && result.first is Map) {
      return Map<String, dynamic>.from(result.first as Map);
    }
    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    return const {};
  }

  List<Map<String, dynamic>> _extractPrimaryList(
      Map<String, dynamic>? response) {
    if (response == null) {
      return const [];
    }
    final result = response['result'] ?? response['Result'] ?? response;
    if (result is List) {
      return result.whereType<Map>().map(Map<String, dynamic>.from).toList();
    }
    if (result is Map) {
      for (final key in const ['items', 'Items']) {
        final items = result[key];
        if (items is List) {
          return items.whereType<Map>().map(Map<String, dynamic>.from).toList();
        }
      }
      for (final value in result.values) {
        if (value is List) {
          final mapped =
              value.whereType<Map>().map(Map<String, dynamic>.from).toList();
          if (mapped.isNotEmpty) {
            return mapped;
          }
        }
      }
    }
    return const [];
  }

  String _readField(Map<String, dynamic> source, List<String> candidates) {
    for (final candidate in candidates) {
      final normalizedCandidate = _normalize(candidate);
      for (final entry in source.entries) {
        if (_normalize(entry.key) != normalizedCandidate) {
          continue;
        }
        final value = _cleanValue(entry.value);
        if (value.isNotEmpty) {
          return value;
        }
      }
    }
    return '';
  }

  String _firstValue(List<String?> values) {
    for (final value in values) {
      final cleaned = _cleanValue(value);
      if (cleaned.isNotEmpty) {
        return cleaned;
      }
    }
    return '-';
  }

  String _cleanValue(Object? value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return '';
    }
    return text;
  }

  String _formatDateValue(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty || normalized == '-') {
      return '-';
    }
    final parsed = DateTime.tryParse(normalized.replaceAll('/', '-'));
    if (parsed == null) {
      return normalized;
    }
    final month = parsed.month.toString().padLeft(2, '0');
    final day = parsed.day.toString().padLeft(2, '0');
    return '${parsed.year}/$month/$day';
  }

  String _normalize(String key) {
    return key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }
}

enum GfsaEmployeeProfileSection {
  personal,
  job,
  qualification,
  service,
}
