import 'package:flutter/material.dart';
import '../auth.dart';
import '../Models/recipes_model.dart';
import '../Models/recipe_ingredients_model.dart';
import '../Models/ratings_model.dart';
import '../Models/steps_model.dart';
import '../controllers/recipes_controller.dart';
import '../controllers/favorites_controller.dart';
import '../controllers/ratings_controller.dart';
import '../controllers/recipe_ingredients_controller.dart';
import '../controllers/shopping_list_controller.dart';
import '../controllers/steps_controller.dart';
import '../widgets/info_card_widget.dart';
import '../widgets/recipe_ingredient_widget.dart';
import '../widgets/recipe_step_widget.dart';
import '../widgets/star_rating_widget.dart';

class Recipescreen extends StatefulWidget {
  const Recipescreen({super.key, required this.idReceita});

  final int idReceita;

  @override
  State<Recipescreen> createState() => _RecipescreenState();
}

class _RecipescreenState extends State<Recipescreen> {
  final ShoppingListController _shoppingListController =
      ShoppingListController();

  late Future<Receita> _receitaFuture;
  late Future<List<RecipeIngredient>> _ingredientsFuture;
  late Future<List<RecipeStep>> _stepsFuture;

  int? _userId;
  bool _isFavorite = false;
  bool _isTogglingFavorite = false;
  bool _isAddingToShoppingList = false;

  RecipeRatingsSummary _ratingsSummary = const RecipeRatingsSummary();
  int _userRating = 0;
  bool _isSubmittingRating = false;

  @override
  void initState() {
    super.initState();
    _receitaFuture = ReceitaService.fetchReceitaPorId(widget.idReceita);
    _ingredientsFuture =
        RecipeIngredientsController.fetchByRecipe(widget.idReceita);
    _stepsFuture = StepsController.fetchByRecipe(widget.idReceita);
    _loadRatingsSummary();
    _loadUserSession();
  }

  Future<void> _loadRatingsSummary() async {
    try {
      final summary = await RatingsController.fetchByRecipe(widget.idReceita);
      if (mounted) {
        setState(() => _ratingsSummary = summary);
      }
    } catch (e) {
      debugPrint('Erro ao carregar avaliações: $e');
    }
  }

  Future<void> _loadUserSession() async {
    final userId = await AuthService.getUserId();
    if (!mounted) return;

    setState(() => _userId = userId);
    if (userId == null) return;

    try {
      final results = await Future.wait([
        FavoritesController.isFavorite(userId, widget.idReceita),
        RatingsController.fetchUserRating(widget.idReceita, userId),
      ]);

      if (!mounted) return;
      setState(() {
        _isFavorite = results[0] as bool;
        _userRating = (results[1] as Rating?)?.classificacao ?? 0;
      });
    } catch (e) {
      debugPrint('Erro ao carregar dados do utilizador: $e');
    }
  }

  void _promptLogin(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'Login',
          onPressed: () => Navigator.pushNamed(context, '/login'),
        ),
      ),
    );
  }

  Future<void> _onRatingSelected(int stars) async {
    final userId = _userId;
    if (userId == null) {
      _promptLogin('Faça login para avaliar receitas.');
      return;
    }
    if (_isSubmittingRating) return;

    final previousRating = _userRating;
    final isRemoving = stars == previousRating;

    setState(() {
      _userRating = isRemoving ? 0 : stars;
      _isSubmittingRating = true;
    });

    final bool success;
    if (isRemoving) {
      success = await RatingsController.removeRating(
        widget.idReceita,
        userId,
      );
    } else {
      final saved = await RatingsController.saveRating(
        userId: userId,
        recipeId: widget.idReceita,
        classificacao: stars,
      );
      success = saved != null;
    }

    if (!mounted) return;

    if (!success) {
      setState(() {
        _userRating = previousRating;
        _isSubmittingRating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isRemoving
                ? 'Não foi possível remover a avaliação.'
                : 'Não foi possível guardar a avaliação.',
          ),
        ),
      );
      return;
    }

    try {
      final updatedSummary =
          await RatingsController.fetchByRecipe(widget.idReceita);
      if (!mounted) return;
      setState(() {
        _ratingsSummary = updatedSummary;
        _isSubmittingRating = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isSubmittingRating = false);
      }
    }
  }

  Future<void> _onFavoritePressed() async {
    final userId = _userId;
    if (userId == null) {
      _promptLogin('Faça login para guardar favoritos.');
      return;
    }
    if (_isTogglingFavorite) return;

    final previous = _isFavorite;
    setState(() {
      _isFavorite = !previous;
      _isTogglingFavorite = true;
    });

    final success = await FavoritesController.toggleFavorite(
      userId: userId,
      recipeId: widget.idReceita,
      isCurrentlyFavorite: previous,
    );

    if (!mounted) return;

    setState(() {
      if (!success) {
        _isFavorite = previous;
      }
      _isTogglingFavorite = false;
    });

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível atualizar os favoritos.'),
        ),
      );
    }
  }

  Future<void> _onAddAllToShoppingList() async {
    final userId = _userId;
    if (userId == null) {
      _promptLogin('Faça login para usar a lista de compras.');
      return;
    }
    if (_isAddingToShoppingList) return;

    setState(() => _isAddingToShoppingList = true);

    try {
      final ingredients = await _ingredientsFuture;
      if (!mounted) return;

      if (ingredients.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nenhum ingrediente para adicionar.'),
          ),
        );
        return;
      }

      final success = await _shoppingListController.addRecipeIngredients(
        userId: userId,
        ingredients: ingredients,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Ingredientes adicionados à lista de compras!'
                : 'Alguns ingredientes não puderam ser adicionados.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao adicionar ingredientes à lista de compras.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isAddingToShoppingList = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F382C)),
        title: const Text(
          'Detalhes da Receita',
          style: TextStyle(
            color: Color(0xFF0F382C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<Receita>(
        future: _receitaFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF0F382C),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro: ${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'Nenhum dado encontrado.',
                style: TextStyle(color: Color(0xFF5C6B64)),
              ),
            );
          }

          final receita = snapshot.data!;

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: 24.0 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 6.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          receita.titulo,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F382C),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed:
                            _isTogglingFavorite ? null : _onFavoritePressed,
                        tooltip: _isFavorite
                            ? 'Remover dos favoritos'
                            : 'Adicionar aos favoritos',
                        icon: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite
                              ? const Color(0xFFD34E36)
                              : const Color(0xFF0F382C),
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
                if (receita.foto.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: Image.network(
                        receita.foto,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 180,
                          width: double.infinity,
                          color: const Color(0xFFE8F2EC),
                          child: const Icon(
                            Icons.broken_image,
                            size: 80,
                            color: Color(0xFF0F382C),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (receita.descricao.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 6.0),
                    child: Text(
                      receita.descricao,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF5C6B64),
                        height: 1.4,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: InfoCard(
                          icon: Icons.timer_outlined,
                          value: '${receita.tempoPreparacao} min',
                          label: 'Preparação',
                        ),
                      ),
                      if (receita.tempoForno > 0) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: InfoCard(
                            icon: Icons.local_fire_department_outlined,
                            value: '${receita.tempoForno} min',
                            label: 'Forno',
                          ),
                        ),
                      ],
                      const SizedBox(width: 8),
                      Expanded(
                        child: InfoCard(
                          icon: Icons.bar_chart,
                          value: receita.dificuldade,
                          label: 'Dificuldade',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InfoCard(
                          icon: Icons.person_outline,
                          value: receita.autorUsername,
                          label: 'Autor',
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 6.0),
                  child: StarRatingWidget(
                    userRating: _userRating,
                    averageRating: _ratingsSummary.media,
                    totalRatings: _ratingsSummary.total,
                    isLoading: _isSubmittingRating,
                    onRate: _onRatingSelected,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: 20.0, right: 20.0, top: 12.0, bottom: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Ingredientes',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F382C),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isAddingToShoppingList
                            ? null
                            : _onAddAllToShoppingList,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F382C),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0x990F382C),
                          disabledForegroundColor: Colors.white,
                          elevation: 2,
                          shadowColor: const Color(0x4D0F382C),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: _isAddingToShoppingList
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.add_shopping_cart, size: 16),
                        label: Text(
                          _isAddingToShoppingList
                              ? 'A adicionar...'
                              : 'Adicionar à lista',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                FutureBuilder<List<RecipeIngredient>>(
                  future: _ingredientsFuture,
                  builder: (context, ingSnapshot) {
                    if (ingSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF0F382C),
                          ),
                        ),
                      );
                    } else if (ingSnapshot.hasError) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 12.0),
                        child: Text(
                          'Erro ao carregar ingredientes.',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      );
                    }

                    final ingredientes = ingSnapshot.data ?? [];
                    if (ingredientes.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 12.0),
                        child: Text(
                          'Nenhum ingrediente listado.',
                          style: TextStyle(color: Color(0xFF5C6B64)),
                        ),
                      );
                    }

                    return ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.builder(
                        shrinkWrap: true,
                        primary: false,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 6.0),
                        itemCount: ingredientes.length,
                        itemBuilder: (context, index) {
                          return RecipeIngredientWidget(
                            ingredient: ingredientes[index],
                          );
                        },
                      ),
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      left: 20.0, right: 20.0, top: 12.0, bottom: 4.0),
                  child: Text(
                    'Passos',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F382C),
                    ),
                  ),
                ),
                FutureBuilder<List<RecipeStep>>(
                  future: _stepsFuture,
                  builder: (context, stepSnapshot) {
                    if (stepSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF0F382C),
                          ),
                        ),
                      );
                    } else if (stepSnapshot.hasError) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 12.0),
                        child: Text(
                          'Erro ao carregar passos.',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      );
                    }

                    final passos = stepSnapshot.data ?? [];
                    if (passos.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 12.0),
                        child: Text(
                          'Nenhum passo listado.',
                          style: TextStyle(color: Color(0xFF5C6B64)),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 6.0),
                      itemCount: passos.length,
                      itemBuilder: (context, index) {
                        return RecipeStepWidget(
                          step: passos[index],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}