class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String>? suggestions;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.suggestions,
  }) : timestamp = timestamp ?? DateTime.now();
}

class ChatbotService {
  static final List<ChatMessage> _history = [];

  static List<ChatMessage> get history => List.unmodifiable(_history);

  static void clearHistory() => _history.clear();

  static ChatMessage getWelcomeMessage() {
    final msg = ChatMessage(
      text: "Hi! I'm Sorty's sustainability assistant. I can help you figure out what to do with your clothes — whether to resell, donate, recycle, or repair them. Ask me anything about clothing care and sustainability!",
      isUser: false,
      suggestions: [
        "How do I know if I should resell?",
        "What clothing can be recycled?",
        "Tips for extending clothing life",
        "Where can I donate clothes?",
      ],
    );
    return msg;
  }

  static ChatMessage processMessage(String userMessage) {
    _history.add(ChatMessage(text: userMessage, isUser: true));

    final lower = userMessage.toLowerCase().trim();
    ChatMessage response;

    if (_matchesAny(lower, ['hello', 'hi', 'hey', 'greetings', 'good morning', 'good afternoon'])) {
      response = _greetingResponse();
    } else if (_matchesAny(lower, ['vancouver', 'near me', 'nearby', 'close to', 'where can i', 'location', 'find', 'shop', 'store'])) {
      response = _locationResponse(lower);
    } else if (_matchesAny(lower, ['resell', 'sell', 'selling', 'marketplace', 'money', 'profit', 'worth'])) {
      response = _resellResponse(lower);
    } else if (_matchesAny(lower, ['donate', 'donation', 'give away', 'charity', 'goodwill', 'shelter'])) {
      response = _donateResponse(lower);
    } else if (_matchesAny(lower, ['recycle', 'recycling', 'textile recycling', 'fabric recycling', 'dispose'])) {
      response = _recycleResponse(lower);
    } else if (_matchesAny(lower, ['repair', 'fix', 'mend', 'sew', 'tailor', 'alteration', 'patch'])) {
      response = _repairResponse(lower);
    } else if (_matchesAny(lower, ['stain', 'stains', 'spot', 'mark', 'spill'])) {
      response = _stainResponse();
    } else if (_matchesAny(lower, ['tear', 'torn', 'rip', 'ripped', 'hole'])) {
      response = _tearResponse();
    } else if (_matchesAny(lower, ['faded', 'fade', 'color', 'colour', 'discolor', 'bleach'])) {
      response = _fadedResponse();
    } else if (_matchesAny(lower, ['pilling', 'pill', 'bobble', 'fuzz', 'lint'])) {
      response = _pillingResponse();
    } else if (_matchesAny(lower, ['shrink', 'shrunk', 'shrinkage', 'too small'])) {
      response = _shrinkageResponse();
    } else if (_matchesAny(lower, ['button', 'buttons', 'missing button', 'zipper', 'zip'])) {
      response = _buttonZipperResponse();
    } else if (_matchesAny(lower, ['sustainable', 'sustainability', 'environment', 'eco', 'green', 'planet', 'climate', 'carbon'])) {
      response = _sustainabilityResponse();
    } else if (_matchesAny(lower, ['fast fashion', 'cheap clothes', 'fast-fashion', 'shein', 'throwaway'])) {
      response = _fastFashionResponse();
    } else if (_matchesAny(lower, ['care', 'wash', 'laundry', 'clean', 'dry clean', 'iron', 'maintain', 'extend', 'last longer', 'longevity', 'preserve'])) {
      response = _careResponse(lower);
    } else if (_matchesAny(lower, ['sort', 'sorting', 'how does', 'how do i', 'use the app', 'how to use'])) {
      response = _howToUseResponse();
    } else if (_matchesAny(lower, ['condition', 'score', 'rating', 'quality', 'assess', 'evaluate'])) {
      response = _conditionResponse();
    } else if (_matchesAny(lower, ['brand', 'label', 'material', 'fabric', 'cotton', 'polyester', 'silk', 'wool', 'linen', 'nylon', 'denim'])) {
      response = _materialResponse(lower);
    } else if (_matchesAny(lower, ['thrift', 'second hand', 'secondhand', 'vintage', 'pre-owned', 'used'])) {
      response = _thriftResponse();
    } else if (_matchesAny(lower, ['swap', 'exchange', 'trade', 'clothing swap'])) {
      response = _swapResponse();
    } else if (_matchesAny(lower, ['thank', 'thanks', 'appreciate', 'helpful'])) {
      response = _thankYouResponse();
    } else if (_matchesAny(lower, ['bye', 'goodbye', 'see you', 'later'])) {
      response = _goodbyeResponse();
    } else {
      response = _defaultResponse();
    }

    _history.add(response);
    return response;
  }

  static bool _matchesAny(String input, List<String> keywords) {
    return keywords.any((kw) => input.contains(kw));
  }

  static ChatMessage _greetingResponse() {
    return ChatMessage(
      text: "Hello! Great to see you here. How can I help you with your clothes today?",
      isUser: false,
      suggestions: [
        "I have damaged clothes",
        "Should I resell or donate?",
        "How to care for my clothes",
        "What can be recycled?",
      ],
    );
  }

  static ChatMessage _resellResponse(String input) {
    return ChatMessage(
      text: "Great question about reselling! Here's when reselling works best:\n\n"
          "✅ **Good candidates for resale:**\n"
          "• Brand-name items in excellent condition\n"
          "• Trendy or designer pieces\n"
          "• Items with original tags still attached\n"
          "• Vintage or unique pieces\n"
          "• Seasonal items in good condition\n\n"
          "💰 **Tips for better resale value:**\n"
          "• Clean and iron items before listing\n"
          "• Take well-lit photos from multiple angles\n"
          "• Research similar items for pricing\n"
          "• Use platforms like Poshmark, Depop, or ThredUp\n\n"
          "Use Sorty's sorting feature to assess your item's condition — if it scores 4 (Excellent), reselling is likely your best option!",
      isUser: false,
      suggestions: [
        "What if condition is not perfect?",
        "Best platforms to resell?",
        "How about donating instead?",
      ],
    );
  }

  static ChatMessage _donateResponse(String input) {
    return ChatMessage(
      text: "Donating is a wonderful way to extend your clothing's life! Here's what you should know:\n\n"
          "✅ **Good candidates for donation:**\n"
          "• Clean items in good, wearable condition\n"
          "• Everyday basics (jeans, t-shirts, sweaters)\n"
          "• Gently used professional attire\n"
          "• Children's clothing they've outgrown\n\n"
          "📍 **Where to donate:**\n"
          "• Local shelters and community centers\n"
          "• Goodwill, Salvation Army, or Value Village\n"
          "• Women's shelters (for professional wear)\n"
          "• Church or community clothing drives\n\n"
          "⚠️ **Please don't donate:**\n"
          "• Stained, torn, or heavily worn items\n"
          "• Underwear or socks with wear\n"
          "• Mildewed or odorous clothing\n\n"
          "Use Sorty's map feature to find nearby donation centers!",
      isUser: false,
      suggestions: [
        "Show me nearby donation spots",
        "My clothes are too damaged to donate",
        "What about recycling?",
      ],
    );
  }

  static ChatMessage _recycleResponse(String input) {
    return ChatMessage(
      text: "Textile recycling keeps clothes out of landfills — even damaged ones! Here's the scoop:\n\n"
          "♻️ **What CAN be recycled:**\n"
          "• Most natural fibers (cotton, wool, silk, linen)\n"
          "• Denim and canvas\n"
          "• Clean polyester and nylon\n"
          "• Old towels, sheets, and curtains\n"
          "• Even stained or torn items!\n\n"
          "🚫 **What usually can't be recycled:**\n"
          "• Wet or mildewed fabrics\n"
          "• Items contaminated with chemicals\n"
          "• Heavily mixed-material garments\n\n"
          "🌍 **How textiles are recycled:**\n"
          "• Natural fibers → shredded into new yarn or insulation\n"
          "• Synthetics → melted and re-spun into fibers\n"
          "• Some become industrial rags or stuffing\n\n"
          "Check Sorty's map for recycling drop-off points near you!",
      isUser: false,
      suggestions: [
        "Where can I recycle near me?",
        "Can damaged clothes be recycled?",
        "What about fast fashion waste?",
      ],
    );
  }

  static ChatMessage _repairResponse(String input) {
    return ChatMessage(
      text: "Repairing clothes is one of the most sustainable choices you can make! Here are some tips:\n\n"
          "🧵 **Common repairs you can DIY:**\n"
          "• Sewing on loose buttons\n"
          "• Patching small holes or tears\n"
          "• Hemming pants or skirts\n"
          "• Fixing loose seams\n"
          "• Removing minor stains\n\n"
          "👔 **When to see a professional:**\n"
          "• Zipper replacements\n"
          "• Major alterations for fit\n"
          "• Leather or suede repairs\n"
          "• Complex tear repairs\n"
          "• Dry-clean-only garment issues\n\n"
          "💡 **Pro tip:** Many cities have repair cafés where volunteers help you fix items for free!",
      isUser: false,
      suggestions: [
        "How to fix a small tear?",
        "Is it worth repairing?",
        "Find repair shops near me",
      ],
    );
  }

  static ChatMessage _stainResponse() {
    return ChatMessage(
      text: "Stains don't always mean the end of a garment! Here's a quick guide:\n\n"
          "🟢 **Minor stains (Level 1):**\n"
          "Small, barely noticeable marks. Try spot cleaning with mild detergent. The item can likely still be resold or donated.\n\n"
          "🟡 **Moderate stains (Level 2):**\n"
          "Visible but localized stains. Try these methods:\n"
          "• White vinegar + baking soda paste\n"
          "• Hydrogen peroxide for whites\n"
          "• OxiClean soak for colored fabrics\n"
          "If stains persist, consider donating or recycling.\n\n"
          "🔴 **Severe stains (Level 3):**\n"
          "Large or set-in stains. The item is best recycled rather than donated.\n\n"
          "Use Sorty's damage marking feature to record stain locations for an accurate assessment!",
      isUser: false,
      suggestions: [
        "What about tears?",
        "Can stained clothes be recycled?",
        "How to prevent stains?",
      ],
    );
  }

  static ChatMessage _tearResponse() {
    return ChatMessage(
      text: "Tears and rips can often be repaired! Here's what to consider:\n\n"
          "🧵 **Small tears (< 3cm):**\n"
          "Usually repairable with basic sewing skills. A simple running stitch or iron-on patch works well.\n\n"
          "✂️ **Large tears (> 3cm):**\n"
          "May need professional repair. Consider:\n"
          "• Visible mending (trendy decorative patches)\n"
          "• Sashiko stitching (Japanese technique)\n"
          "• Professional tailor\n\n"
          "🔴 **Multiple tears (2+):**\n"
          "If the garment has multiple tears, it's generally better to recycle it, as repair costs may exceed the item's value.\n\n"
          "Sorty's assessment accounts for tear size and quantity to give you the best recommendation!",
      isUser: false,
      suggestions: [
        "How about pilling?",
        "Repair vs. recycle?",
        "Sort my clothes now",
      ],
    );
  }

  static ChatMessage _fadedResponse() {
    return ChatMessage(
      text: "Faded or discolored clothing has several options:\n\n"
          "🎨 **Mild fading (Level 1):**\n"
          "Barely noticeable — still suitable for resale or donation.\n\n"
          "🎨 **Moderate fading (Level 2):**\n"
          "Try fabric dye to restore color! Rit Dye and Dylon are popular options. Consider donating if you don't want to dye.\n\n"
          "🎨 **Severe fading (Level 3):**\n"
          "Significantly faded items are best recycled. However, some vintage enthusiasts love sun-faded denim!\n\n"
          "💡 **Prevention tips:**\n"
          "• Wash dark clothes inside out\n"
          "• Use cold water\n"
          "• Avoid direct sunlight when drying\n"
          "• Use color-safe detergent",
      isUser: false,
      suggestions: [
        "How to dye clothes at home?",
        "What about shrinkage?",
        "Tips for laundry care",
      ],
    );
  }

  static ChatMessage _pillingResponse() {
    return ChatMessage(
      text: "Pilling is those annoying little fabric balls that form on clothing. Here's what to know:\n\n"
          "🔵 **What causes pilling:**\n"
          "Friction during wear and washing. Common on synthetic blends, cashmere, and knits.\n\n"
          "🧹 **How to remove pilling:**\n"
          "• Fabric shaver/defuzzer (best option)\n"
          "• Pumice stone for sweaters\n"
          "• Razor blade (carefully!)\n"
          "• Lint roller for light pilling\n\n"
          "🛡️ **Prevention:**\n"
          "• Wash inside out on gentle cycle\n"
          "• Use a mesh laundry bag\n"
          "• Air dry when possible\n"
          "• Avoid overloading the washer\n\n"
          "Even with extensive pilling, items can usually be recycled!",
      isUser: false,
      suggestions: [
        "Best fabric shavers?",
        "What fabrics pill the most?",
        "How to extend clothing life",
      ],
    );
  }

  static ChatMessage _shrinkageResponse() {
    return ChatMessage(
      text: "Shrunken clothes can sometimes be saved! Here's what to try:\n\n"
          "🔄 **Unshrinking methods:**\n"
          "• Soak in lukewarm water with hair conditioner for 30 minutes, then gently stretch\n"
          "• Baby shampoo soak works for wool\n"
          "• Steam and stretch on an ironing board\n\n"
          "📏 **If it can't be unshrunk:**\n"
          "• Mildly shrunken → donate (someone smaller may love it!)\n"
          "• Severely shrunken → recycle\n"
          "• Repurpose as a child's garment if appropriate\n\n"
          "💡 **Prevention:**\n"
          "• Always read care labels\n"
          "• Wash cotton in cold water\n"
          "• Air dry wool and delicates\n"
          "• Avoid high heat in the dryer",
      isUser: false,
      suggestions: [
        "What about faded colors?",
        "How to read care labels",
        "Assess my clothing now",
      ],
    );
  }

  static ChatMessage _buttonZipperResponse() {
    return ChatMessage(
      text: "Missing buttons and broken zippers are among the easiest repairs!\n\n"
          "🔘 **Buttons:**\n"
          "• Check inside the garment — many have spare buttons sewn into the label area\n"
          "• Match buttons at a fabric store\n"
          "• Sewing on a button takes just 5 minutes with basic supplies\n\n"
          "🔗 **Zippers:**\n"
          "• Stuck zipper: try rubbing with graphite pencil or bar soap\n"
          "• Separated zipper: a plier squeeze on the slider often fixes it\n"
          "• Broken zipper: replacement is a common tailor service (~\$10-20)\n\n"
          "These small fixes can extend a garment's life by years!",
      isUser: false,
      suggestions: [
        "How to sew a button",
        "Find a tailor near me",
        "Other common repairs",
      ],
    );
  }

  static ChatMessage _sustainabilityResponse() {
    return ChatMessage(
      text: "Fashion sustainability is crucial for our planet! Here are some powerful facts:\n\n"
          "🌍 **The impact of fashion:**\n"
          "• The fashion industry produces ~10% of global carbon emissions\n"
          "• 85% of textiles end up in landfills each year\n"
          "• It takes ~2,700 liters of water to make one cotton t-shirt\n"
          "• Synthetic fabrics shed microplastics in every wash\n\n"
          "💚 **How YOU can make a difference:**\n"
          "• Buy less, choose well, make it last\n"
          "• Use Sorty to find the best next life for your clothes\n"
          "• Support brands with transparent supply chains\n"
          "• Choose natural fibers when possible\n"
          "• Repair before replacing\n"
          "• Organize clothing swaps with friends\n\n"
          "Every garment diverted from landfill makes a difference!",
      isUser: false,
      suggestions: [
        "What is fast fashion?",
        "How to shop sustainably",
        "Sort my clothes now",
      ],
    );
  }

  static ChatMessage _fastFashionResponse() {
    return ChatMessage(
      text: "Fast fashion is one of the biggest environmental challenges we face:\n\n"
          "⚡ **What is fast fashion?**\n"
          "Mass-produced, trend-driven clothing designed to be worn a few times and discarded.\n\n"
          "📊 **The numbers:**\n"
          "• Average garment is worn only 7 times before disposal\n"
          "• 92 million tons of textile waste is created annually\n"
          "• Fast fashion workers often earn below living wages\n\n"
          "🔄 **Breaking the cycle:**\n"
          "• Build a capsule wardrobe with versatile pieces\n"
          "• Try the 30-wears test before buying\n"
          "• Shop secondhand first\n"
          "• Learn basic mending skills\n"
          "• Use apps like Sorty to keep clothes in circulation\n\n"
          "Even fast fashion items deserve a second chance — sort them with Sorty!",
      isUser: false,
      suggestions: [
        "Tips for sustainable shopping",
        "How to build a capsule wardrobe",
        "Can cheap clothes be recycled?",
      ],
    );
  }

  static ChatMessage _careResponse(String input) {
    if (_matchesAny(input, ['cotton'])) {
      return ChatMessage(
        text: "🧵 **How to care for cotton:**\n\n"
            "**Washing:**\n"
            "• Machine wash in cold or warm water (hot causes shrinkage)\n"
            "• Separate whites from colors\n"
            "• Use gentle detergent — skip bleach on colored cotton\n"
            "• Turn inside out to preserve color\n\n"
            "**Drying:**\n"
            "• Tumble dry low or air dry (prevents shrinkage)\n"
            "• Remove promptly to minimize wrinkles\n"
            "• Reshape while damp if needed\n\n"
            "**Ironing:**\n"
            "• Iron while slightly damp on medium-high heat\n"
            "• Use steam for stubborn wrinkles\n\n"
            "**Storage:**\n"
            "• Fold t-shirts and heavy cotton items\n"
            "• Hang button-downs and dresses\n"
            "• Ensure fully dry before storing to prevent mildew\n\n"
            "💡 Cotton is very durable — with proper care it lasts 5+ years easily!",
        isUser: false,
        suggestions: ["Care for polyester", "Care for wool", "Stain removal tips"],
      );
    } else if (_matchesAny(input, ['polyester', 'synthetic'])) {
      return ChatMessage(
        text: "🧵 **How to care for polyester:**\n\n"
            "**Washing:**\n"
            "• Machine wash cold (warm max) — polyester is heat-sensitive\n"
            "• Use a Guppyfriend bag to catch microplastics\n"
            "• Gentle cycle is best\n"
            "• Avoid fabric softener (reduces moisture-wicking)\n\n"
            "**Drying:**\n"
            "• Air dry whenever possible\n"
            "• If using dryer: low heat only, remove immediately\n"
            "• High heat can cause permanent creases\n\n"
            "**Ironing:**\n"
            "• Low heat only, or use a pressing cloth\n"
            "• Steam works well\n\n"
            "⚠️ **Microplastic tip:** Polyester sheds microfibers every wash. Use a microfiber-catching laundry bag!",
        isUser: false,
        suggestions: ["Care for cotton", "Care for silk", "What are microplastics?"],
      );
    } else if (_matchesAny(input, ['wool', 'cashmere', 'merino'])) {
      return ChatMessage(
        text: "🧵 **How to care for wool & cashmere:**\n\n"
            "**Washing:**\n"
            "• Hand wash in cold water with wool-specific detergent\n"
            "• Never wring — gently squeeze excess water\n"
            "• If machine washing: wool cycle, cold, in a mesh bag\n"
            "• Wash sparingly — wool is naturally odor-resistant\n\n"
            "**Drying:**\n"
            "• Lay flat on a towel to air dry (NEVER hang — causes stretching)\n"
            "• Reshape while damp\n"
            "• Keep away from direct heat\n\n"
            "**De-pilling:**\n"
            "• Use a cashmere comb or fabric shaver regularly\n\n"
            "**Storage:**\n"
            "• Fold, never hang\n"
            "• Use cedar balls to deter moths\n"
            "• Store in breathable bags, not plastic\n\n"
            "💡 Quality wool can last decades with proper care!",
        isUser: false,
        suggestions: ["Care for silk", "How to de-pill", "Care for denim"],
      );
    } else if (_matchesAny(input, ['silk'])) {
      return ChatMessage(
        text: "🧵 **How to care for silk:**\n\n"
            "**Washing:**\n"
            "• Hand wash in cold water with pH-neutral detergent\n"
            "• Soak briefly (5 min max), gently agitate\n"
            "• Never use bleach or harsh chemicals\n"
            "• Some silks are dry-clean only — always check the label\n\n"
            "**Drying:**\n"
            "• Roll in a towel to absorb water\n"
            "• Lay flat or hang in shade\n"
            "• Never tumble dry\n\n"
            "**Ironing:**\n"
            "• Iron inside out on lowest setting while slightly damp\n"
            "• Use a pressing cloth\n\n"
            "💎 Silk is a luxury fiber — well-cared-for silk items hold high resale value!",
        isUser: false,
        suggestions: ["Care for wool", "Care for linen", "Resell silk items"],
      );
    } else if (_matchesAny(input, ['denim', 'jeans'])) {
      return ChatMessage(
        text: "🧵 **How to care for denim:**\n\n"
            "**Washing:**\n"
            "• Wash as infrequently as possible (every 5-10 wears)\n"
            "• Turn inside out, cold water, gentle cycle\n"
            "• Spot clean stains instead of full washes\n"
            "• Use vinegar in the rinse cycle to set color\n\n"
            "**Drying:**\n"
            "• Air dry by hanging from the waistband\n"
            "• Dryer on low if needed, remove while slightly damp\n\n"
            "**Freshening (no-wash method):**\n"
            "• Hang outside in fresh air\n"
            "• Put in freezer overnight to kill bacteria\n"
            "• Spot treat with a damp cloth\n\n"
            "♻️ Denim is one of the most recyclable fabrics! Many brands accept old jeans.",
        isUser: false,
        suggestions: ["Recycle jeans", "Remove denim stains", "Care for cotton"],
      );
    } else {
      return ChatMessage(
        text: "Proper care extends your clothing's life significantly! Here are the essentials:\n\n"
            "🧺 **Washing:**\n"
            "• Wash in cold water (saves energy + prevents shrinking)\n"
            "• Turn clothes inside out\n"
            "• Use a gentle cycle for delicates\n"
            "• Don't overload the machine\n"
            "• Use mesh bags for bras and knits\n\n"
            "🌬️ **Drying:**\n"
            "• Air dry when possible (extends life dramatically)\n"
            "• If using a dryer, use low heat\n"
            "• Remove clothes promptly to prevent wrinkles\n\n"
            "📦 **Storage:**\n"
            "• Store clean clothes only\n"
            "• Use cedar blocks instead of mothballs\n"
            "• Fold heavy knits (hanging stretches them)\n"
            "• Keep out of direct sunlight\n\n"
            "💡 Ask me about specific fabrics — cotton, polyester, wool, silk, or denim!",
        isUser: false,
        suggestions: [
          "How to care for cotton",
          "How to care for wool",
          "Care for denim/jeans",
          "Care for silk",
        ],
      );
    }
  }

  static ChatMessage _howToUseResponse() {
    return ChatMessage(
      text: "Here's how to use Sorty to sort your clothes:\n\n"
          "📱 **Step 1: Take Photos**\n"
          "Photograph your garment from the front, back, and the brand tag.\n\n"
          "🔍 **Step 2: Mark Damage**\n"
          "Tap on the front/back photos to mark any damage areas (stains, tears, pilling, etc.) and select the severity.\n\n"
          "📋 **Step 3: Quick Survey (Optional)**\n"
          "Answer a few questions about the item — how long you've owned it, the brand, and condition.\n\n"
          "⚡ **Step 4: Get Your Recommendation**\n"
          "Sorty analyzes everything and recommends whether to Resell, Donate, Repair, or Recycle.\n\n"
          "🗺️ **Step 5: Find Locations**\n"
          "View nearby locations on the map where you can take your item.\n\n"
          "Ready to start? Head to the Sort tab!",
      isUser: false,
      suggestions: [
        "What do condition scores mean?",
        "Sort my clothes now",
        "Tell me about sustainability",
      ],
    );
  }

  static ChatMessage _conditionResponse() {
    return ChatMessage(
      text: "Sorty uses a condition scoring system to recommend the best action:\n\n"
          "⭐ **Score 4 — Excellent → Resell**\n"
          "No visible damage, like-new condition. These items have resale value!\n\n"
          "⭐ **Score 3 — Good → Donate**\n"
          "Minor wear but fully functional. Perfect for donation.\n\n"
          "⭐ **Score 2 — Fair → Repair**\n"
          "Has repairable damage (small tears, loose buttons). Worth fixing!\n\n"
          "⭐ **Score 1 — Poor → Recycle**\n"
          "Significant damage that makes wearing impractical. Recycle to give the materials new life.\n\n"
          "The score is determined by the damage types and severity you mark during sorting.",
      isUser: false,
      suggestions: [
        "How to improve my score?",
        "What damage types are assessed?",
        "Sort my clothes now",
      ],
    );
  }

  static ChatMessage _materialResponse(String input) {
    String materialInfo = "";
    if (input.contains('cotton')) {
      materialInfo = "🧵 **Cotton:** Natural, breathable, biodegradable. Wash cold, air dry. Recyclable into new yarn or industrial rags.";
    } else if (input.contains('polyester')) {
      materialInfo = "🧵 **Polyester:** Synthetic, durable, wrinkle-resistant. Can be recycled into new fibers. Sheds microplastics — use a Guppyfriend bag when washing.";
    } else if (input.contains('silk')) {
      materialInfo = "🧵 **Silk:** Natural protein fiber, luxurious feel. Dry clean or hand wash in cold. Biodegradable but best resold due to high value.";
    } else if (input.contains('wool')) {
      materialInfo = "🧵 **Wool:** Natural, warm, naturally odor-resistant. Wash sparingly in cold water. Recyclable and biodegradable.";
    } else if (input.contains('linen')) {
      materialInfo = "🧵 **Linen:** Natural flax fiber, very durable. Gets softer with each wash. Highly sustainable and fully biodegradable.";
    } else if (input.contains('denim')) {
      materialInfo = "🧵 **Denim:** Sturdy cotton twill. Extremely durable and highly recyclable. Many programs specifically collect old jeans.";
    } else if (input.contains('nylon')) {
      materialInfo = "🧵 **Nylon:** Synthetic, strong, elastic. Can be recycled (Econyl turns ocean waste nylon into new fiber). Not biodegradable.";
    } else {
      materialInfo = "Different fabrics have different sustainability profiles. Natural fibers (cotton, wool, silk, linen) are generally biodegradable, while synthetics (polyester, nylon) can be recycled but persist in the environment.";
    }

    return ChatMessage(
      text: "$materialInfo\n\n"
          "📋 **General tips:**\n"
          "• Check the care label for fabric content\n"
          "• Natural fibers are easier to recycle\n"
          "• Blended fabrics are harder to recycle\n"
          "• Brand tags help identify quality and value",
      isUser: false,
      suggestions: [
        "Which fabrics are most sustainable?",
        "How to care for different fabrics",
        "Sort my clothes now",
      ],
    );
  }

  static ChatMessage _thriftResponse() {
    return ChatMessage(
      text: "Thrift and secondhand shopping is fantastic for sustainability!\n\n"
          "🛍️ **Benefits of thrifting:**\n"
          "• Reduces demand for new production\n"
          "• Saves water, energy, and raw materials\n"
          "• Unique finds and vintage pieces\n"
          "• Much more affordable\n"
          "• Keeps clothes out of landfills\n\n"
          "📍 **Where to find secondhand:**\n"
          "• Thrift stores (Value Village, Goodwill)\n"
          "• Online platforms (ThredUp, Poshmark, Depop)\n"
          "• Consignment shops\n"
          "• Garage sales and estate sales\n"
          "• Clothing swap events\n\n"
          "When you're done with thrifted items, sort them with Sorty to continue the cycle!",
      isUser: false,
      suggestions: [
        "Best thrift store tips",
        "How about clothing swaps?",
        "Sustainability facts",
      ],
    );
  }

  static ChatMessage _swapResponse() {
    return ChatMessage(
      text: "Clothing swaps are a fun, zero-cost way to refresh your wardrobe!\n\n"
          "🔄 **How to organize a swap:**\n"
          "1. Invite friends or community members\n"
          "2. Set a minimum quality standard\n"
          "3. Organize by size and category\n"
          "4. Leftover items → donate or recycle\n\n"
          "📍 **Find swaps near you:**\n"
          "• Check local community centers\n"
          "• Facebook groups for clothing swaps\n"
          "• University/college events\n"
          "• Sustainable fashion meetups\n\n"
          "Use Sorty to assess which items are swap-worthy (score 3-4) before your next event!",
      isUser: false,
      suggestions: [
        "Tips for what to bring",
        "How to donate leftovers",
        "Sustainability impact",
      ],
    );
  }

  static ChatMessage _thankYouResponse() {
    return ChatMessage(
      text: "You're welcome! I'm happy to help you make sustainable choices with your clothing. Every item you sort responsibly makes a real difference for our planet! 🌍\n\n"
          "Is there anything else you'd like to know?",
      isUser: false,
      suggestions: [
        "Sort my clothes now",
        "More sustainability tips",
        "How does Sorty work?",
      ],
    );
  }

  static ChatMessage _goodbyeResponse() {
    return ChatMessage(
      text: "Thanks for chatting! Remember — there's no such thing as \"throwing away\" clothes. Everything goes somewhere. Let Sorty help you make sure it goes to the right place! 👋🌿",
      isUser: false,
    );
  }

  static ChatMessage _locationResponse(String input) {
    if (_matchesAny(input, ['resell', 'sell', 'consign'])) {
      return ChatMessage(
        text: "Here are the best places to resell clothes in Vancouver:\n\n"
            "👗 **Consignment & Resale Shops:**\n"
            "• **Hunter & Hare** — 311 W Cordova St, Gastown\n"
            "• **Mintage Vintage** — 242 E Hastings St\n"
            "• **Front & Company** — 3772 Main St\n"
            "• **Turnabout Luxury Resale** — 3121 Granville St\n"
            "• **Mine & Yours** — 2302 Main St\n\n"
            "📱 **Online Platforms:**\n"
            "• Poshmark, Depop, ThredUp, Facebook Marketplace\n"
            "• Vestiaire Collective (for luxury items)\n\n"
            "💡 **Tip:** Items in excellent condition with brand tags sell fastest. Clean and photograph well!",
        isUser: false,
        suggestions: ["Where to donate?", "Recycling near me", "Repair shops in Vancouver"],
      );
    } else if (_matchesAny(input, ['donate', 'donation', 'give'])) {
      return ChatMessage(
        text: "Donation drop-off points in Vancouver:\n\n"
            "🏠 **Thrift Stores:**\n"
            "• **Salvation Army** — Multiple locations (Main St, Commercial Dr)\n"
            "• **Value Village** — 1820 E Hastings St\n"
            "• **Big Brothers** — 1338 W 6th Ave\n\n"
            "💚 **Community Centers:**\n"
            "• **Downtown Eastside Women's Centre** — 302 Columbia St\n"
            "• **Union Gospel Mission** — 616 E Cordova St\n"
            "• **Covenant House** — 326 W Pender St (youth clothing)\n\n"
            "📦 **Donation Bins:**\n"
            "• BC SPCA clothing bins at various locations\n"
            "• Diabetes Canada bins in parking lots citywide\n\n"
            "⚠️ Only donate clean items in wearable condition!",
        isUser: false,
        suggestions: ["What can I donate?", "Resell instead?", "Recycling options"],
      );
    } else if (_matchesAny(input, ['recycle', 'recycling', 'drop off', 'drop-off'])) {
      return ChatMessage(
        text: "Textile recycling locations in Vancouver:\n\n"
            "♻️ **Dedicated Textile Recycling:**\n"
            "• **Our Social Fabric** — 310 W Hastings St (accepts all textiles)\n"
            "• **FabCycle** — 312 Main St (creative reuse)\n"
            "• **Metro Vancouver Recycling Depots** — Multiple locations\n\n"
            "🏪 **Retail Take-Back Programs:**\n"
            "• **H&M** — Any garment, any brand, any condition (Robson St location)\n"
            "• **UNIQLO** — 725 Granville St (UNIQLO items only)\n"
            "• **Levi's** — Accepts any brand of jeans\n"
            "• **The North Face** — Clothes The Loop program\n\n"
            "📍 Even stained, torn, or heavily worn items can be recycled. Don't throw textiles in the trash!",
        isUser: false,
        suggestions: ["What can be recycled?", "Repair options nearby", "Map of locations"],
      );
    } else if (_matchesAny(input, ['repair', 'fix', 'mend', 'tailor', 'sew'])) {
      return ChatMessage(
        text: "Repair services in Vancouver:\n\n"
            "🧵 **Tailors & Alterations:**\n"
            "• **Busy Bee Tailor** — 2183 W 4th Ave, Kitsilano\n"
            "• **Sew & Sew Alterations** — 873 Beatty St, Yaletown\n"
            "• **Main Street Mending Co.** — 4391 Main St\n\n"
            "🔧 **Repair Cafés (Free!):**\n"
            "• **Vancouver Repair Café** — Monthly at various community centers\n"
            "• **East Van Repair Café** — Saturdays at Britannia Community Centre\n"
            "• Check Facebook for 'Vancouver Repair Café' for upcoming dates\n\n"
            "🧽 **Specialty:**\n"
            "• **Darvonda Shoe & Luggage Repair** — leather/shoe repair\n"
            "• **Golden Touch Dry Cleaners** — stain removal experts\n\n"
            "💡 Many repairs cost \$5-20 and can extend a garment's life by years!",
        isUser: false,
        suggestions: ["DIY repair tips", "Is it worth repairing?", "Sort my clothes"],
      );
    } else {
      return ChatMessage(
        text: "Here's where to go in Vancouver based on your garment's condition:\n\n"
            "✨ **Excellent condition → Resell**\n"
            "Hunter & Hare, Mintage Vintage, Front & Company\n\n"
            "👍 **Good condition → Donate**\n"
            "Salvation Army, Value Village, Big Brothers\n\n"
            "🔧 **Needs repair → Repair**\n"
            "Busy Bee Tailor, Vancouver Repair Café\n\n"
            "♻️ **Too damaged → Recycle**\n"
            "Our Social Fabric, H&M take-back, FabCycle\n\n"
            "Use Sorty's Sort feature to find out which option is best for your garment, then check the map for directions!",
        isUser: false,
        suggestions: ["Resell shops near me", "Where to donate?", "Recycling drop-offs", "Repair cafés"],
      );
    }
  }

  static ChatMessage _defaultResponse() {
    return ChatMessage(
      text: "That's an interesting question! While I'm still learning, here are some things I can help you with:\n\n"
          "• **Sorting decisions** — resell, donate, recycle, or repair\n"
          "• **Damage assessment** — stains, tears, pilling, fading\n"
          "• **Clothing care** — washing, storage, and maintenance tips\n"
          "• **Sustainability** — environmental impact and eco-friendly choices\n"
          "• **Using Sorty** — how the app works\n\n"
          "Try asking about one of these topics!",
      isUser: false,
      suggestions: [
        "How does Sorty work?",
        "Tips for clothing care",
        "Sustainability facts",
        "What can be recycled?",
      ],
    );
  }
}
