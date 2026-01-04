using Microsoft.ML;
using Microsoft.ML.Data;
using Microsoft.Extensions.Logging;

namespace ileriWebProje.Services.ML
{
    public class PricePredictor
    {
        private readonly ILogger<PricePredictor> _logger;
        private ITransformer? _model;
        private MLContext _mlContext = new MLContext(seed: 1);

        public bool IsModelLoaded => _model != null;

        public PricePredictor(ILogger<PricePredictor> logger)
        {
            _logger = logger;
        }

        public void BuildAndTrain(string csvPath)
        {
            try
            {
                if (!File.Exists(csvPath))
                {
                    _logger.LogWarning("CSV not found at {path}. Predictor will use heuristic.", csvPath);
                    _model = null;
                    return;
                }

                var loader = _mlContext.Data.CreateTextLoader(new TextLoader.Options
                {
                    HasHeader = true,
                    Separators = new[] { ',' },
                    Columns = new[]
                    {
                        new TextLoader.Column("RESIDENTIAL_UNITS", DataKind.Single, 0),
                        new TextLoader.Column("TOTAL_UNITS", DataKind.Single, 1),
                        new TextLoader.Column("AGE", DataKind.Single, 5),
                        new TextLoader.Column("BUILDING_CLASS_D4", DataKind.Single, 6),
                        new TextLoader.Column("BUILDING_CLASS_H3", DataKind.Single, 7),
                        new TextLoader.Column("BUILDING_CLASS_Other", DataKind.Single, 8),
                        new TextLoader.Column("BUILDING_CLASS_R4", DataKind.Single, 9),
                        new TextLoader.Column("BUILDING_CLASS_RH", DataKind.Single, 10),
                        new TextLoader.Column("TAX_CLASS_0", DataKind.Single, 16),
                        new TextLoader.Column("TAX_CLASS_4", DataKind.Single, 17),
                        new TextLoader.Column("TAX_CLASS_Other", DataKind.Single, 18),
                        new TextLoader.Column("SALE_PRICE_W", DataKind.Single, 19),
                    }
                });

                var data = loader.Load(csvPath);

                var pipeline = _mlContext.Transforms.CopyColumns(outputColumnName: "Label", inputColumnName: "SALE_PRICE_W")
                    .Append(_mlContext.Transforms.Concatenate("Features", new[] { 
                        "RESIDENTIAL_UNITS", "TOTAL_UNITS", "AGE",
                        "BUILDING_CLASS_D4", "BUILDING_CLASS_H3", "BUILDING_CLASS_Other", "BUILDING_CLASS_R4", "BUILDING_CLASS_RH",
                        "TAX_CLASS_0", "TAX_CLASS_4", "TAX_CLASS_Other"
                    }))
                    .Append(_mlContext.Regression.Trainers.FastForest(labelColumnName: "Label", featureColumnName: "Features"));

                _model = pipeline.Fit(data);
                _logger.LogInformation("Price predictor trained from CSV.");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to train price predictor.");
                _model = null;
            }
        }

        public float Predict(float residentialUnits, float totalUnits, float age, string buildingClass = "", string taxClass = "", float? areaSqm = null, int? roomCount = null, int? bathroomCount = null, int? floorNumber = null, int? buildingAge = null, bool? hasParking = null, bool? hasElevator = null)
        {
            if (_model == null)
            {
                _logger.LogWarning("ML model not loaded. Using fallback heuristic.");
                var baseValue = 200000f;
                var unitValue = totalUnits * 150000f;
                var residentialBonus = residentialUnits * 100000f;
                var agePenalty = age * 3000f;
                
                var areaBonus = (areaSqm ?? 0f) * 2000f;
                var roomBonus = (roomCount ?? 0) * 50000f;
                var bathroomBonus = (bathroomCount ?? 0) * 30000f;
                var floorBonus = (floorNumber ?? 0) * 5000f;
                var buildingAgePenalty = (buildingAge ?? 0) * 2000f;
                var parkingBonus = (hasParking == true) ? 50000f : 0f;
                var elevatorBonus = (hasElevator == true) ? 30000f : 0f;
                
                var estimate = baseValue + unitValue + residentialBonus - agePenalty + areaBonus + roomBonus + bathroomBonus + floorBonus - buildingAgePenalty + parkingBonus + elevatorBonus;
                return Math.Max(100000f, estimate);
            }

            try
            {
                var engine = _mlContext.Model.CreatePredictionEngine<ModelInput, ModelOutput>(_model);
                var input = new ModelInput
                {
                    RESIDENTIAL_UNITS = residentialUnits,
                    TOTAL_UNITS = totalUnits,
                    AGE = age,
                    BUILDING_CLASS_D4 = buildingClass == "D4" ? 1f : 0f,
                    BUILDING_CLASS_H3 = buildingClass == "H3" ? 1f : 0f,
                    BUILDING_CLASS_Other = buildingClass == "Other" ? 1f : 0f,
                    BUILDING_CLASS_R4 = buildingClass == "R4" ? 1f : 0f,
                    BUILDING_CLASS_RH = buildingClass == "RH" ? 1f : 0f,
                    TAX_CLASS_0 = taxClass == "0" ? 1f : 0f,
                    TAX_CLASS_4 = taxClass == "4" ? 1f : 0f,
                    TAX_CLASS_Other = taxClass == "Other" ? 1f : 0f
                };
                var pred = engine.Predict(input);
                var predictedValue = pred.Score;
                
                _logger.LogInformation("ML prediction: RU={ru}, TU={tu}, Age={age}, BC={bc}, TC={tc} → Price=${price:F2}", 
                    residentialUnits, totalUnits, age, buildingClass, taxClass, predictedValue);
                
                if (predictedValue <= 0 || float.IsNaN(predictedValue) || float.IsInfinity(predictedValue))
                {
                    _logger.LogWarning("ML prediction invalid ({value}), using fallback.", predictedValue);
                    var baseValue = 200000f;
                    var unitValue = totalUnits * 150000f;
                    var residentialBonus = residentialUnits * 100000f;
                    var agePenalty = age * 3000f;
                    
                    var areaBonus = (areaSqm ?? 0f) * 2000f;
                    var roomBonus = (roomCount ?? 0) * 50000f;
                    var bathroomBonus = (bathroomCount ?? 0) * 30000f;
                    var floorBonus = (floorNumber ?? 0) * 5000f;
                    var buildingAgePenalty = (buildingAge ?? 0) * 2000f;
                    var parkingBonus = (hasParking == true) ? 50000f : 0f;
                    var elevatorBonus = (hasElevator == true) ? 30000f : 0f;
                    
                    var estimate = baseValue + unitValue + residentialBonus - agePenalty + areaBonus + roomBonus + bathroomBonus + floorBonus - buildingAgePenalty + parkingBonus + elevatorBonus;
                    return Math.Max(100000f, estimate);
                }
                
                return predictedValue;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during ML prediction, using fallback.");
                var baseValue = 200000f;
                var unitValue = totalUnits * 150000f;
                var residentialBonus = residentialUnits * 100000f;
                var agePenalty = age * 3000f;
                
                var areaBonus = (areaSqm ?? 0f) * 2000f;
                var roomBonus = (roomCount ?? 0) * 50000f;
                var bathroomBonus = (bathroomCount ?? 0) * 30000f;
                var floorBonus = (floorNumber ?? 0) * 5000f;
                var buildingAgePenalty = (buildingAge ?? 0) * 2000f;
                var parkingBonus = (hasParking == true) ? 50000f : 0f;
                var elevatorBonus = (hasElevator == true) ? 30000f : 0f;
                
                var estimate = baseValue + unitValue + residentialBonus - agePenalty + areaBonus + roomBonus + bathroomBonus + floorBonus - buildingAgePenalty + parkingBonus + elevatorBonus;
                return Math.Max(100000f, estimate);
            }
        }

        public class ModelInput
        {
            [ColumnName("RESIDENTIAL_UNITS")] public float RESIDENTIAL_UNITS { get; set; }
            [ColumnName("TOTAL_UNITS")] public float TOTAL_UNITS { get; set; }
            [ColumnName("AGE")] public float AGE { get; set; }
            [ColumnName("BUILDING_CLASS_D4")] public float BUILDING_CLASS_D4 { get; set; }
            [ColumnName("BUILDING_CLASS_H3")] public float BUILDING_CLASS_H3 { get; set; }
            [ColumnName("BUILDING_CLASS_Other")] public float BUILDING_CLASS_Other { get; set; }
            [ColumnName("BUILDING_CLASS_R4")] public float BUILDING_CLASS_R4 { get; set; }
            [ColumnName("BUILDING_CLASS_RH")] public float BUILDING_CLASS_RH { get; set; }
            [ColumnName("TAX_CLASS_0")] public float TAX_CLASS_0 { get; set; }
            [ColumnName("TAX_CLASS_4")] public float TAX_CLASS_4 { get; set; }
            [ColumnName("TAX_CLASS_Other")] public float TAX_CLASS_Other { get; set; }
        }

        public class ModelOutput
        {
            [ColumnName("Score")] public float Score { get; set; }
        }
    }
}
