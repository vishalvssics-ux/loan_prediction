import '../../domain/entities/guidance_article.dart';

class FinancialGuidanceDataSource {
  List<GuidanceArticle> getFinancialTips() => const [
        GuidanceArticle(
          id: 'TIP-1',
          title: 'Keep Credit Utilization Under 30%',
          category: 'Credit Health',
          summary:
              'Using less than 30% of your total credit limit signals responsible credit behavior to AI underwriting models.',
          actionPoint: 'Request a limit increase or split expenses across cards.',
        ),
        GuidanceArticle(
          id: 'TIP-2',
          title: 'Follow the 50/30/20 Budget Rule',
          category: 'Savings',
          summary:
              'Allocate 50% of income to needs, 30% to wants, and at least 20% to savings and debt repayment.',
          actionPoint: 'Automate an emergency fund transfer on salary day.',
        ),
        GuidanceArticle(
          id: 'TIP-3',
          title: 'Avoid Back-to-Back Loan Applications',
          category: 'Eligibility',
          summary:
              'Multiple hard credit inquiries in a short span temporarily dip your credit score.',
          actionPoint: 'Use AI pre-eligibility checks before formal applications.',
        ),
      ];

  List<GuidanceArticle> getDebtManagementSuggestions() => const [
        GuidanceArticle(
          id: 'DEBT-1',
          title: 'Debt Avalanche Strategy',
          category: 'High-Interest Focus',
          summary:
              'Prioritize paying off credit cards and personal loans with the highest interest rates first while paying minimums on others.',
          actionPoint: 'Saves maximum total interest over 12–24 months.',
        ),
        GuidanceArticle(
          id: 'DEBT-2',
          title: 'Consolidate Fragmented EMIs',
          category: 'Simplification',
          summary:
              'Combine 3+ high-APR credit card balances into a single lower-rate personal loan with one predictable EMI.',
          actionPoint: 'Compare consolidated EMI vs. current monthly outflow.',
        ),
        GuidanceArticle(
          id: 'DEBT-3',
          title: 'Target DTI Ratio Below 35%',
          category: 'Affordability',
          summary:
              'Lenders prefer total monthly EMIs to stay under 35%–40% of net monthly take-home pay.',
          actionPoint: 'Prepay small loans using annual bonuses.',
        ),
      ];
}
