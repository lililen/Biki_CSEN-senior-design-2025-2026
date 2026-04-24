@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Stack(
      children: [
        _buildBackground(),
        _buildContent(),
      ],
    ),
  );
}