import 'package:flutter/material.dart';

class StarRatingWidget extends StatelessWidget {
  final int userRating;
  final double averageRating;
  final int totalRatings;
  final bool isLoading;
  final ValueChanged<int>? onRate;

  const StarRatingWidget({
    super.key,
    required this.userRating,
    required this.averageRating,
    required this.totalRatings,
    this.isLoading = false,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasRatings = totalRatings > 0;
    final String countLabel =
        totalRatings == 1 ? '1 avaliação' : '$totalRatings avaliações';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: const Color(0xFFE2E8E4)),
      ),
      child: Row(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) {
              final starValue = index + 1;
              final isSelected = starValue <= userRating;

              return InkWell(
                onTap: (isLoading || onRate == null)
                    ? null
                    : () => onRate!(starValue),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(3.0),
                  child: Icon(
                    isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 26,
                    color: isSelected
                        ? const Color(0xFFE5A429)
                        : const Color(0xFF9AA8A1),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF0F382C),
                      ),
                    )
                  : hasRatings
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: Color(0xFFE5A429),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  averageRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F382C),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              countLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF5C6B64),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        )
                      : const Text(
                          'Sem avaliações',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF5C6B64),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
            ),
          ),
        ],
      ),
    );
  }
}