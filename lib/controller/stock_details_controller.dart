import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:html/dom.dart' as dom;
import '../models/stock_details_model.dart';

class StockDetailsController extends GetxController {
  var isLoading = false.obs;
  var stockDetails = Rxn<StockDetailsModel>();

  Future<void> fetchStockDetails(String urlPart) async {
    try {
      isLoading.value = true;
      // urlPart often starts with /symbols/
      String fullUrl = "https://in.tradingview.com$urlPart";
      final response = await http.get(Uri.parse(fullUrl));
      dom.Document html = dom.Document.html(response.body);

      Map<String, String> keyStats = {};
      var keyStatsContent = html.querySelector('div[data-qa-id="key-stats-id-content"]');
      if (keyStatsContent != null && keyStatsContent.children.isNotEmpty) {
        var container = keyStatsContent.children.first;
        for (var block in container.children) {
          if (block.children.length >= 2) {
            String label = block.children[0].text.trim();
            String value = block.children[1].text.trim();
            
            label = label.replaceAll('Show definition', '').trim();
            value = value.replaceAll('Copy ISIN', '').replaceAll('Copy cfi code', '').replaceAll('More', '').trim();
            
            if (label.isNotEmpty && value.isNotEmpty) {
              keyStats[label] = value;
            }
          }
        }
      }

      Map<String, String> companyInfo = {};
      String description = "";
      var companyInfoContent = html.querySelector('div[data-qa-id="company-info-id-content"]');
      if (companyInfoContent != null && companyInfoContent.children.isNotEmpty) {
        var contentDiv = companyInfoContent.children.first;
        if (contentDiv.children.isNotEmpty) {
          var container = contentDiv.children.first;
          for (var block in container.children) {
            if (block.children.length >= 2) {
              String label = block.children[0].text.trim();
              String value = block.children[1].text.trim();
              
              label = label.replaceAll('Show definition', '').trim();
              if (label.startsWith("Identifiers")) {
                label = "Identifiers";
              }
              value = value.replaceAll('Copy cfi code', '').replaceAll('Copy ISIN', '').replaceAll('More', '').trim();
              
              if (label.isNotEmpty && value.isNotEmpty) {
                companyInfo[label] = value;
              }
            }
          }
        }

        if (contentDiv.children.length > 1) {
          description = contentDiv.children[1].text.trim();
          description = description.replaceAll('Show more', '').trim();
        }
      }

      stockDetails.value = StockDetailsModel(
        keyStats: keyStats,
        companyInfo: companyInfo,
        description: description,
      );
    } catch (e) {
      print("Error fetching stock details: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
