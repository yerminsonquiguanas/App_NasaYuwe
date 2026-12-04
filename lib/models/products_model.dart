import 'text_common_model.dart';

/// Un producto con su nombre en Nasa Yuwe, su significado, imagen y sonido.
class Product {
  const Product({
    required this.id,
    required this.word,
    required this.meaning,
    required this.emoji,
    required this.image,
    required this.audio,
  });

  final String id;
  final String word;
  final String meaning;
  final String emoji;
  final String image;
  final String audio;
}

/// Modelo de la pantalla de productos.
class ProductsModel {
  const ProductsModel({
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.products,
  });

  final String title;
  final TextCommon common;
  final String listenLabel;
  final String previousLabel;
  final String nextLabel;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<Product> products;

  int get total => products.length;

  static final predeterminado = _build();

  static ProductsModel _build() {
    const imageDir = 'assets/images/products';
    const audioDir = 'assets/audio/products';

    Product product(String id, String word, String meaning, String emoji) => Product(
          id: id,
          word: word,
          meaning: meaning,
          emoji: emoji,
          image: '$imageDir/prod_$id.jpg',
          audio: '$audioDir/prod_$id.mp3',
        );

    return ProductsModel(
      title: 'Los Productos',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      products: [
        product('yuca', 'Nxaa', 'Yuca', '🥔'),
        product('platano', 'Plaad', 'Plátano', '🍌'),
        product('cafe', 'Fxtũ nxinx', 'Café', '☕'),
        product('limon', 'Lximun', 'Limón', '🍋'),
        product('ajos', 'Akhus', 'Ajos', '🧄'),
        product('arracacha', "Ã's", 'Arracacha', '🥕'),
        product('zapallo', 'Ape', 'Zapallo', '🎃'),
        product('cebolla', 'Spuulxa', 'Cebolla', '🧅'),
        product('cilantro', "Me'suk", 'Cilantro', '🌿'),
        product('cana', 'Nxusxa', 'Caña', '🎋'),
        product('guineo', 'Knenxũ', 'Guineo', '🍌'),
        product('aji', 'Ãwã', 'Ají', '🌶️'),
      ],
    );
  }
}