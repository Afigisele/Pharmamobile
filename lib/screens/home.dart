import 'package:flutter/material.dart';
import 'package:pharmamobile/services/categorie_service.dart';
import 'package:pharmamobile/services/commande_service.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../models/produit.dart';
import '../services/produit_service.dart';
import 'package:pharmamobile/models/panier_item.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List<Produit>> futureProduits;
  List<Produit> allProduits = [];
  List<Produit> filteredProduits = [];
  List<PanierItem> panier = [];

  final TextEditingController searchController = TextEditingController();
  late stt.SpeechToText _speech;
  bool _isListening = false;

  late CommandeService commandeService;
  final int utilisateurId =
      1; // À adapter plus tard avec l'utilisateur connecté

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    commandeService = CommandeService();
    _loadProduits();
  }

  Future<void> _loadProduits() async {
    try {
      final produits = await ProduitService().getProduits();
      print("Produits chargés dans _loadProduits : ${produits.length}");
      setState(() {
        allProduits = produits;
        filteredProduits = produits;
      });
    } catch (e) {
      print("Erreur lors du chargement des produits : $e");
    }
  }

  void _filterProduits(String query) {
    final results =
        allProduits
            .where(
              (produit) =>
                  produit.nom.toLowerCase().startsWith(query.toLowerCase()),
            )
            .toList();

    setState(() {
      filteredProduits = results;
    });
  }

  Future<void> _refreshProduits() async {
    setState(() {
      searchController.clear();
      filteredProduits.clear();
    });
    await _loadProduits();
  }

  Future<void> _onMicroPressed() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            setState(() {
              searchController.text = result.recognizedWords;
              _filterProduits(result.recognizedWords);
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _showDetailsProduit(Produit produit) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text(produit.nom),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(
                  'http://10.150.15.18:8080/images${produit.imagePath}',
                  errorBuilder:
                      (context, error, stackTrace) =>
                          const Icon(Icons.broken_image),
                ),
                const SizedBox(height: 10),
                Text(
                  produit.description,
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  "Prix : ${produit.prixUnitaire.toInt()} FCFA",
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Fermer"),
              ),
            ],
          ),
    );
  }

  void _showPanier() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            if (panier.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: Text("Votre panier est vide.")),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Mon Panier",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      itemCount: panier.length,
                      itemBuilder: (context, index) {
                        final item = panier[index];
                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(Icons.medication, size: 32),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.produit.nom,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove),
                                            onPressed: () {
                                              setState(() {
                                                if (item.quantite > 1) {
                                                  item.quantite--;
                                                  item.produit.stock++;
                                                } else {
                                                  panier.removeAt(index);
                                                }
                                              });
                                              setModalState(() {});
                                            },
                                          ),
                                          Text(
                                            item.quantite.toString(),
                                            style: const TextStyle(
                                              fontSize: 18,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add),
                                            onPressed: () {
                                              if (item.produit.stock > 0) {
                                                setState(() {
                                                  item.quantite++;
                                                  item.produit.stock--;
                                                });
                                                setModalState(() {});
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "${(item.produit.prixUnitaire * item.quantite).toInt()} FCFA",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          item.produit.stock += item.quantite;
                                          panier.removeAt(index);
                                        });
                                        setModalState(() {});
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Total : ${totalPanier.toInt()} FCFA",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.shopping_bag),
                      label: const Text(
                        "Passer Commande",
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        try {
                          Navigator.pop(context); // Ferme le modal

                          // Envoie vers l'API
                          await commandeService.passerCommande(
                            utilisateurId:
                                utilisateurId.toString(),
                            panier: panier,
                          );

                          // Vider le panier local
                          setState(() {
                            panier.clear();
                          });

                          // Affiche les commandes après un petit délai
                          Future.delayed(const Duration(milliseconds: 500), () {
                            _afficherListeCommandes(); // ta méthode personnalisée
                          });
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Erreur : $e")),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _passerCommande() async {
    try {
      int utilisateurId =
          1; // 🔹 À récupérer dynamiquement si tu as une session
      await CommandeService().passerCommande(
        utilisateurId: utilisateurId.toString(),
        panier: panier,
      );
      setState(() {
        panier.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Commande envoyée avec succès"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _ajouterAuPanier(Produit produit) {
    setState(() {
      if (produit.stock > 0) {
        produit.stock--;

        final existant = panier.firstWhere(
          (item) => item.produit.id == produit.id,
          orElse: () => PanierItem(produit: produit, quantite: 0),
        );

        if (existant.quantite == 0) {
          panier.add(PanierItem(produit: produit, quantite: 1));
        } else {
          existant.quantite++;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${produit.nom} ajouté au panier")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${produit.nom} est en rupture de stock")),
        );
      }
    });
  }

  void _showProfilOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Mon profil",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
                  label: const Text("S'inscrire"),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/register');
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.login),
                  label: const Text("Se connecter"),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/login');
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _afficherCategories() async {
    try {
      final categories = await CategorieService().getCategories();
      showModalBottomSheet(
        context: context,
        builder: (context) {
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final categorie = categories[index];
              return ListTile(
                title: Text(categorie),
                onTap: () {
                  Navigator.pop(context);
                  _filtrerParCategorie(categorie);
                },
              );
            },
          );
        },
      );
    } catch (e) {
      print("Erreur catégories : $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible de charger les catégories")),
      );
    }
  }

  void _filtrerParCategorie(String categorie) async {
    try {
      final produits = await ProduitService().getProduitsParCategorie(
        categorie,
      );

      setState(() {
        filteredProduits = produits;
      });

      if (produits.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Aucun produit trouvé pour cette catégorie"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur de chargement des produits : $e")),
      );
    }
  }

  void _afficherListeCommandes() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              const Text(
                "Mes Commandes",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: 3, // Remplace par ta liste réelle
                  itemBuilder: (context, index) {
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long),
                        title: Text("Commande n° ${index + 1}"),
                        subtitle: const Text("Statut : En attente"),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          // TODO: Détail d’une commande
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    print('Nombre produits à afficher: ${filteredProduits.length}');
    return Scaffold(
      appBar: AppBar(
        title: const Text("Produits"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            tooltip: "Actualiser",
            onPressed: _refreshProduits,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onTap: _afficherCategories,
              decoration: InputDecoration(
                hintText: 'Rechercher un produit...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                  onPressed: _onMicroPressed,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshProduits,
              child:
                  filteredProduits.isEmpty
                      ? const Center(child: Text("Aucun produit trouvé."))
                      : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        itemCount: filteredProduits.length,
                        itemBuilder: (context, index) {
                          final produit = filteredProduits[index];
                          return Card(
                            elevation: 4,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: GestureDetector(
                                      onTap:
                                          () => _showDetailsProduit(
                                            produit,
                                          ), // 🔹 Nouvelle fonction
                                      child: AspectRatio(
                                        aspectRatio: 3 / 2,
                                        child: Image.network(
                                          'http://10.150.15.18:8080${produit.imagePath}',
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Container(
                                              color: Colors.grey[150],
                                              alignment: Alignment.center,
                                              child: const Icon(
                                                Icons.broken_image,
                                                size: 30,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: Text(
                                      produit.nom,
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: Text(
                                      "Prix : ${produit.prixUnitaire.toInt()} FCFA",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      onPressed:
                                          () => _ajouterAuPanier(produit),
                                      child: const Text(
                                        "Ajouter au panier",
                                        style: TextStyle(
                                          fontSize:
                                              20, // 🔹 Taille du texte augmentée
                                          fontWeight:
                                              FontWeight
                                                  .bold, // (Optionnel) mettre en gras
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Mon panier
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.shopping_cart,
                        color: Color.fromARGB(255, 0, 3, 5),
                      ),
                      onPressed: _showPanier,
                    ),
                    const Text("Mon Panier", style: TextStyle(fontSize: 12)),
                  ],
                ),

                // Commandes
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.list_alt,
                        color: Color.fromARGB(255, 0, 3, 5),
                      ),
                      onPressed:
                          _afficherListeCommandes, // Remplace le SnackBar
                    ),
                    const Text("Commandes", style: TextStyle(fontSize: 12)),
                  ],
                ),

                // Profil
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.person,
                        color: Color.fromARGB(255, 0, 3, 5),
                      ),
                      onPressed: () => _showProfilOptions(context),
                    ),
                    const Text("Profil", style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double get totalPanier {
    return panier.fold(
      0,
      (total, item) => total + (item.produit.prixUnitaire * item.quantite),
    );
  }
}
