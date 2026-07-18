import '../../../core/models/common.dart';

/// Mirrors `types/expense.ts`.
class ExpenseDto {
  final String id;
  final String complexId;
  final String title;
  final String? description;
  final double totalAmount;
  final ExpenseDistributionMode distributionModes;
  final String issuedAt;
  final String? receiptImageUrl;

  const ExpenseDto({
    required this.id,
    required this.complexId,
    required this.title,
    required this.description,
    required this.totalAmount,
    required this.distributionModes,
    required this.issuedAt,
    required this.receiptImageUrl,
  });

  factory ExpenseDto.fromJson(Map<String, dynamic> json) => ExpenseDto(
        id: json['id'] as String,
        complexId: json['complexId'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        distributionModes: ExpenseDistributionMode.fromValue(json['distributionModes'] as int),
        issuedAt: json['issuedAt'] as String,
        receiptImageUrl: json['receiptImageUrl'] as String?,
      );
}

class CreateExpenseDto {
  final String complexId;
  final String title;
  final String? description;
  final double totalAmount;
  final ExpenseDistributionMode distributionModes;
  final String issuedAt;

  const CreateExpenseDto({
    required this.complexId,
    required this.title,
    required this.description,
    required this.totalAmount,
    required this.distributionModes,
    required this.issuedAt,
  });

  Map<String, dynamic> toJson() => {
        'complexId': complexId,
        'title': title,
        'description': description,
        'totalAmount': totalAmount,
        'distributionModes': distributionModes.value,
        'issuedAt': issuedAt,
      };
}

class ExpenseShareDto {
  final String id;
  final String expenseId;
  final String flatId;
  final String flatNumber;
  final double amount;
  final bool isPaid;
  final String? paidAt;

  const ExpenseShareDto({
    required this.id,
    required this.expenseId,
    required this.flatId,
    required this.flatNumber,
    required this.amount,
    required this.isPaid,
    required this.paidAt,
  });

  factory ExpenseShareDto.fromJson(Map<String, dynamic> json) => ExpenseShareDto(
        id: json['id'] as String,
        expenseId: json['expenseId'] as String,
        flatId: json['flatId'] as String,
        flatNumber: json['flatNumber'] as String,
        amount: (json['amount'] as num).toDouble(),
        isPaid: json['isPaid'] as bool,
        paidAt: json['paidAt'] as String?,
      );
}
