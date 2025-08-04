import 'package:pharmamobile/models/produit.dart';

class PanierItem {
  final Produit produit;
  int quantite;

  PanierItem({required this.produit, required this.quantite});
}
