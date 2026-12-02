//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ApiClient {
  ApiClient({this.basePath = 'http://localhost', this.authentication,});

  final String basePath;
  final Authentication? authentication;

  var _client = Client();
  final _defaultHeaderMap = <String, String>{};

  /// Returns the current HTTP [Client] instance to use in this class.
  ///
  /// The return value is guaranteed to never be null.
  Client get client => _client;

  /// Requests to use a new HTTP [Client] in this class.
  set client(Client newClient) {
    _client = newClient;
  }

  Map<String, String> get defaultHeaderMap => _defaultHeaderMap;

  void addDefaultHeader(String key, String value) {
     _defaultHeaderMap[key] = value;
  }

  // We don't use a Map<String, String> for queryParams.
  // If collectionFormat is 'multi', a key might appear multiple times.
  Future<Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType, {
    Future<void>? abortTrigger,
  }) async {
    await authentication?.applyToParams(queryParams, headerParams);

    headerParams.addAll(_defaultHeaderMap);
    if (contentType != null) {
      headerParams['Content-Type'] = contentType;
    }

    final urlEncodedQueryParams = queryParams.map((param) => '$param');
    final queryString = urlEncodedQueryParams.isNotEmpty ? '?${urlEncodedQueryParams.join('&')}' : '';
    final uri = Uri.parse('$basePath$path$queryString');

    try {
      // Special case for uploading a single file which isn't a 'multipart/form-data'.
      if (
        body is MultipartFile && (contentType == null ||
        !contentType.toLowerCase().startsWith('multipart/form-data'))
      ) {
        final request = AbortableStreamedRequest(method, uri, abortTrigger: abortTrigger);
        request.headers.addAll(headerParams);
        request.contentLength = body.length;
        body.finalize().listen(
          request.sink.add,
          onDone: request.sink.close,
          onError: (Object error, StackTrace trace) => request.sink.close(),
          cancelOnError: true,
        );
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      if (body is MultipartRequest) {
        final request = AbortableMultipartRequest(method, uri, abortTrigger: abortTrigger);
        request.fields.addAll(body.fields);
        request.files.addAll(body.files);
        request.headers.addAll(body.headers);
        request.headers.addAll(headerParams);
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      final msgBody = contentType == 'application/x-www-form-urlencoded'
        ? formParams
        : await serializeAsync(body);
      final nullableHeaderParams = headerParams.isEmpty ? null : headerParams;

      final request = AbortableRequest(method, uri, abortTrigger: abortTrigger);
      if (nullableHeaderParams != null) {
        request.headers.addAll(nullableHeaderParams);
      }
      if (msgBody is String && msgBody.isNotEmpty) {
        request.body = msgBody;
      } else if (msgBody is List<int> && msgBody.isNotEmpty) {
        request.bodyBytes = msgBody;
      } else if (msgBody is Map<String, String>) {
        request.bodyFields = msgBody;
      }
      final response = await _client.send(request);
      return Response.fromStream(response);
    } on SocketException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }
  }

  Future<dynamic> deserializeAsync(String value, String targetType, {bool growable = false,}) async =>
    deserialize(value, targetType, growable: growable);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use deserializeAsync() instead.')
  dynamic deserialize(String value, String targetType, {bool growable = false,}) {
    // Remove all spaces. Necessary for regular expressions as well.
    targetType = targetType.replaceAll(' ', '');

    // If the expected target type is String, nothing to do...
    return targetType == 'String'
      ? value
      : fromJson(json.decode(value), targetType, growable: growable);
  }

  Future<String> serializeAsync(Object? value) async => serialize(value);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use serializeAsync() instead.')
  String serialize(Object? value) => value == null ? '' : json.encode(value);

  /// Returns a native instance of an OpenAPI class matching the [specified type][targetType].
  static dynamic fromJson(dynamic value, String targetType, {bool growable = false,}) {
    try {
      switch (targetType) {
        case 'String':
          return value is String ? value : value.toString();
        case 'int':
          return value is int ? value : int.parse('$value');
        case 'double':
          return value is double ? value : double.parse('$value');
        case 'bool':
          if (value is bool) {
            return value;
          }
          final valueString = '$value'.toLowerCase();
          return valueString == 'true' || valueString == '1';
        case 'DateTime':
          return value is DateTime ? value : DateTime.tryParse(value);
        case 'AccessRecoveryRequest':
          return AccessRecoveryRequest.fromJson(value);
        case 'AccountEventBody':
          return AccountEventBody.fromJson(value);
        case 'AccountPendingResponse':
          return AccountPendingResponse.fromJson(value);
        case 'AddressResponse':
          return AddressResponse.fromJson(value);
        case 'AdjustmentBody':
          return AdjustmentBody.fromJson(value);
        case 'AdjustmentDecisionResponse':
          return AdjustmentDecisionResponse.fromJson(value);
        case 'AdjustmentResponse':
          return AdjustmentResponse.fromJson(value);
        case 'AdminReviewDetail':
          return AdminReviewDetail.fromJson(value);
        case 'AdminReviewPhoto':
          return AdminReviewPhoto.fromJson(value);
        case 'AdminTradeListResponse':
          return AdminTradeListResponse.fromJson(value);
        case 'AdminTradeResponse':
          return AdminTradeResponse.fromJson(value);
        case 'AgendaItem':
          return AgendaItem.fromJson(value);
        case 'AgendaResponse':
          return AgendaResponse.fromJson(value);
        case 'AgendaZone':
          return AgendaZone.fromJson(value);
        case 'AnswerReviewBody':
          return AnswerReviewBody.fromJson(value);
        case 'AppealBody':
          return AppealBody.fromJson(value);
        case 'AppealQueueItem':
          return AppealQueueItem.fromJson(value);
        case 'AppealQueuePage':
          return AppealQueuePage.fromJson(value);
        case 'AppealResolutionBody':
          return AppealResolutionBody.fromJson(value);
        case 'AppealResolutionResult':
          return AppealResolutionResult.fromJson(value);
        case 'AppealResult':
          return AppealResult.fromJson(value);
        case 'Appointment':
          return Appointment.fromJson(value);
        case 'AppointmentPlace':
          return AppointmentPlace.fromJson(value);
        case 'ArrivalBody':
          return ArrivalBody.fromJson(value);
        case 'AutocompleteResponse':
          return AutocompleteResponse.fromJson(value);
        case 'AvailabilityBody':
          return AvailabilityBody.fromJson(value);
        case 'AvailabilityResponse':
          return AvailabilityResponse.fromJson(value);
        case 'AvisoInterno':
          return AvisoInterno.fromJson(value);
        case 'BitacoraBody':
          return BitacoraBody.fromJson(value);
        case 'BitacoraResponse':
          return BitacoraResponse.fromJson(value);
        case 'BlockEventBody':
          return BlockEventBody.fromJson(value);
        case 'BlockedPage':
          return BlockedPage.fromJson(value);
        case 'BlockedPerson':
          return BlockedPerson.fromJson(value);
        case 'BorradorCotizacionResponse':
          return BorradorCotizacionResponse.fromJson(value);
        case 'BusquedaInterpretacion':
          return BusquedaInterpretacion.fromJson(value);
        case 'BusquedaItem':
          return BusquedaItem.fromJson(value);
        case 'BusquedaOficio':
          return BusquedaOficio.fromJson(value);
        case 'BusquedaResponse':
          return BusquedaResponse.fromJson(value);
        case 'CancelRequestBody':
          return CancelRequestBody.fromJson(value);
        case 'CancelRequestResponse':
          return CancelRequestResponse.fromJson(value);
        case 'CancelVisitBody':
          return CancelVisitBody.fromJson(value);
        case 'CancelVisitResponse':
          return CancelVisitResponse.fromJson(value);
        case 'ChatBlockCreated':
          return ChatBlockCreated.fromJson(value);
        case 'ChatBlockedItem':
          return ChatBlockedItem.fromJson(value);
        case 'ChatBlockedPage':
          return ChatBlockedPage.fromJson(value);
        case 'ChooseQuoteBody':
          return ChooseQuoteBody.fromJson(value);
        case 'ChosenTechnician':
          return ChosenTechnician.fromJson(value);
        case 'ClientAbsentResponse':
          return ClientAbsentResponse.fromJson(value);
        case 'ConfirmPhoneChangeRequest':
          return ConfirmPhoneChangeRequest.fromJson(value);
        case 'ConsentResponse':
          return ConsentResponse.fromJson(value);
        case 'Contraparte':
          return Contraparte.fromJson(value);
        case 'ContraparteInterna':
          return ContraparteInterna.fromJson(value);
        case 'ConversacionBody':
          return ConversacionBody.fromJson(value);
        case 'ConversacionExportada':
          return ConversacionExportada.fromJson(value);
        case 'ConversacionItem':
          return ConversacionItem.fromJson(value);
        case 'ConversacionPage':
          return ConversacionPage.fromJson(value);
        case 'ConversacionView':
          return ConversacionView.fromJson(value);
        case 'CoverageResponse':
          return CoverageResponse.fromJson(value);
        case 'CrearConversacionBody':
          return CrearConversacionBody.fromJson(value);
        case 'CreateAddressRequest':
          return CreateAddressRequest.fromJson(value);
        case 'CreateItemRequest':
          return CreateItemRequest.fromJson(value);
        case 'CreateReportBody':
          return CreateReportBody.fromJson(value);
        case 'CreateRequestBody':
          return CreateRequestBody.fromJson(value);
        case 'CreateReviewBody':
          return CreateReviewBody.fromJson(value);
        case 'CreateServiceBody':
          return CreateServiceBody.fromJson(value);
        case 'CreateTradeBody':
          return CreateTradeBody.fromJson(value);
        case 'CreateVerificationRequest':
          return CreateVerificationRequest.fromJson(value);
        case 'CreatedReview':
          return CreatedReview.fromJson(value);
        case 'CursorPageOfHistoryEntryResponse':
          return CursorPageOfHistoryEntryResponse.fromJson(value);
        case 'CursorPageOfHistoryItemResponse':
          return CursorPageOfHistoryItemResponse.fromJson(value);
        case 'CursorPageOfMensajeView':
          return CursorPageOfMensajeView.fromJson(value);
        case 'DayScheduleDto':
          return DayScheduleDto.fromJson(value);
        case 'DecisionBody':
          return DecisionBody.fromJson(value);
        case 'DeleteAccountRequest':
          return DeleteAccountRequest.fromJson(value);
        case 'DeleteTechnicianBody':
          return DeleteTechnicianBody.fromJson(value);
        case 'DeletionScheduledResponse':
          return DeletionScheduledResponse.fromJson(value);
        case 'DeletionStartedResponse':
          return DeletionStartedResponse.fromJson(value);
        case 'EnviarMensajeRequest':
          return EnviarMensajeRequest.fromJson(value);
        case 'EventoDeBloqueo':
          return EventoDeBloqueo.fromJson(value);
        case 'EventoInterno':
          return EventoInterno.fromJson(value);
        case 'ExploreIdea':
          return ExploreIdea.fromJson(value);
        case 'ExploreResponse':
          return ExploreResponse.fromJson(value);
        case 'ExploreService':
          return ExploreService.fromJson(value);
        case 'ExportacionMensajeriaResponse':
          return ExportacionMensajeriaResponse.fromJson(value);
        case 'ExtendRequestResponse':
          return ExtendRequestResponse.fromJson(value);
        case 'FinalQuoteBody':
          return FinalQuoteBody.fromJson(value);
        case 'FinalQuoteDecisionResponse':
          return FinalQuoteDecisionResponse.fromJson(value);
        case 'FinalQuoteReadResponse':
          return FinalQuoteReadResponse.fromJson(value);
        case 'FinalQuoteResponse':
          return FinalQuoteResponse.fromJson(value);
        case 'FinishVisitBody':
          return FinishVisitBody.fromJson(value);
        case 'FinishVisitResponse':
          return FinishVisitResponse.fromJson(value);
        case 'FirebaseExchangeRequest':
          return FirebaseExchangeRequest.fromJson(value);
        case 'HideReviewBody':
          return HideReviewBody.fromJson(value);
        case 'HistoryEntryResponse':
          return HistoryEntryResponse.fromJson(value);
        case 'HistoryItemResponse':
          return HistoryItemResponse.fromJson(value);
        case 'IdDispositivo':
          return IdDispositivo.fromJson(value);
        case 'ImagenConfirmadaResponse':
          return ImagenConfirmadaResponse.fromJson(value);
        case 'InboxItem':
          return InboxItem.fromJson(value);
        case 'InboxNeighborhood':
          return InboxNeighborhood.fromJson(value);
        case 'InboxResponse':
          return InboxResponse.fromJson(value);
        case 'ItemResponse':
          return ItemResponse.fromJson(value);
        case 'LatestExportResponse':
          return LatestExportResponse.fromJson(value);
        case 'LeidoBody':
          return LeidoBody.fromJson(value);
        case 'MapGroup':
          return MapGroup.fromJson(value);
        case 'MapResponse':
          return MapResponse.fromJson(value);
        case 'MarketReference':
          return MarketReference.fromJson(value);
        case 'MensajeParaAsistente':
          return MensajeParaAsistente.fromJson(value);
        case 'MensajePropioExportado':
          return MensajePropioExportado.fromJson(value);
        case 'MensajeResponse':
          return MensajeResponse.fromJson(value);
        case 'MensajeView':
          return MensajeView.fromJson(value);
        case 'MyQuote':
          return MyQuote.fromJson(value);
        case 'MyQuotePage':
          return MyQuotePage.fromJson(value);
        case 'MyTechnicianProfileResponse':
          return MyTechnicianProfileResponse.fromJson(value);
        case 'NeighborhoodAtPointColoniaResponse':
          return NeighborhoodAtPointColoniaResponse.fromJson(value);
        case 'NeighborhoodAtPointResponse':
          return NeighborhoodAtPointResponse.fromJson(value);
        case 'NeighborhoodExistsResponse':
          return NeighborhoodExistsResponse.fromJson(value);
        case 'NoLeidasView':
          return NoLeidasView.fromJson(value);
        case 'NotFinishedBody':
          return NotFinishedBody.fromJson(value);
        case 'NotFinishedReportEventBody':
          return NotFinishedReportEventBody.fromJson(value);
        case 'NotFinishedReportResponse':
          return NotFinishedReportResponse.fromJson(value);
        case 'NotFinishedResponse':
          return NotFinishedResponse.fromJson(value);
        case 'NoticeListResponse':
          return NoticeListResponse.fromJson(value);
        case 'NoticePreferenceChange':
          return NoticePreferenceChange.fromJson(value);
        case 'NoticePreferenceResponse':
          return NoticePreferenceResponse.fromJson(value);
        case 'NoticePreferencesResponse':
          return NoticePreferencesResponse.fromJson(value);
        case 'NoticeResponse':
          return NoticeResponse.fromJson(value);
        case 'OficioResponse':
          return OficioResponse.fromJson(value);
        case 'OficioSugeridoResponse':
          return OficioSugeridoResponse.fromJson(value);
        case 'OpinionModeratedEventBody':
          return OpinionModeratedEventBody.fromJson(value);
        case 'PanelAccesoResponse':
          return PanelAccesoResponse.fromJson(value);
        case 'PanelActivacionRequest':
          return PanelActivacionRequest.fromJson(value);
        case 'PanelActivacionResponse':
          return PanelActivacionResponse.fromJson(value);
        case 'PanelCelularRequest':
          return PanelCelularRequest.fromJson(value);
        case 'PanelCelularResponse':
          return PanelCelularResponse.fromJson(value);
        case 'PanelPermissionCheckBody':
          return PanelPermissionCheckBody.fromJson(value);
        case 'PanelPermissionCheckResponse':
          return PanelPermissionCheckResponse.fromJson(value);
        case 'PanelTotpRequest':
          return PanelTotpRequest.fromJson(value);
        case 'PedirSubidaImagenRequest':
          return PedirSubidaImagenRequest.fromJson(value);
        case 'PendingAdjustmentItem':
          return PendingAdjustmentItem.fromJson(value);
        case 'PendingAdjustmentsResponse':
          return PendingAdjustmentsResponse.fromJson(value);
        case 'PendingGroupResponse':
          return PendingGroupResponse.fromJson(value);
        case 'PendingResponse':
          return PendingResponse.fromJson(value);
        case 'PermisoConversacion':
          return PermisoConversacion.fromJson(value);
        case 'PhoneAvailabilityRequest':
          return PhoneAvailabilityRequest.fromJson(value);
        case 'PhotoConfirmedResponse':
          return PhotoConfirmedResponse.fromJson(value);
        case 'PhotoPermissionBody':
          return PhotoPermissionBody.fromJson(value);
        case 'PhotoPermissionResponse':
          return PhotoPermissionResponse.fromJson(value);
        case 'ProblemDetails':
          return ProblemDetails.fromJson(value);
        case 'ProfileResponse':
          return ProfileResponse.fromJson(value);
        case 'QuoteComparison':
          return QuoteComparison.fromJson(value);
        case 'QuoteComparisonItem':
          return QuoteComparisonItem.fromJson(value);
        case 'QuoteRequest':
          return QuoteRequest.fromJson(value);
        case 'QuoteResponse':
          return QuoteResponse.fromJson(value);
        case 'QuoteTechnician':
          return QuoteTechnician.fromJson(value);
        case 'RangoPrecioResponse':
          return RangoPrecioResponse.fromJson(value);
        case 'RecoveryVerificationInfo':
          return RecoveryVerificationInfo.fromJson(value);
        case 'RefreshRequest':
          return RefreshRequest.fromJson(value);
        case 'RefreshResponse':
          return RefreshResponse.fromJson(value);
        case 'RegisterTechnicianBody':
          return RegisterTechnicianBody.fromJson(value);
        case 'RegistroDispositivo':
          return RegistroDispositivo.fromJson(value);
        case 'ReportAppealView':
          return ReportAppealView.fromJson(value);
        case 'ReportCreated':
          return ReportCreated.fromJson(value);
        case 'ReportDecisionBody':
          return ReportDecisionBody.fromJson(value);
        case 'ReportDecisionResult':
          return ReportDecisionResult.fromJson(value);
        case 'ReportDetail':
          return ReportDetail.fromJson(value);
        case 'ReportEvidenceLink':
          return ReportEvidenceLink.fromJson(value);
        case 'ReportPage':
          return ReportPage.fromJson(value);
        case 'ReportQueueItem':
          return ReportQueueItem.fromJson(value);
        case 'ReportQueuePage':
          return ReportQueuePage.fromJson(value);
        case 'ReportReferenceBody':
          return ReportReferenceBody.fromJson(value);
        case 'ReportReferenceView':
          return ReportReferenceView.fromJson(value);
        case 'ReportSummary':
          return ReportSummary.fromJson(value);
        case 'ReputationResponse':
          return ReputationResponse.fromJson(value);
        case 'RequestNeighborhood':
          return RequestNeighborhood.fromJson(value);
        case 'RequestPage':
          return RequestPage.fromJson(value);
        case 'RequestPhoto':
          return RequestPhoto.fromJson(value);
        case 'RequestResponse':
          return RequestResponse.fromJson(value);
        case 'RequestSummary':
          return RequestSummary.fromJson(value);
        case 'RequestTrade':
          return RequestTrade.fromJson(value);
        case 'RescheduleBody':
          return RescheduleBody.fromJson(value);
        case 'RescheduleProposalResponse':
          return RescheduleProposalResponse.fromJson(value);
        case 'RescheduleReplyBody':
          return RescheduleReplyBody.fromJson(value);
        case 'RescheduleReplyResponse':
          return RescheduleReplyResponse.fromJson(value);
        case 'ResumenChatResponse':
          return ResumenChatResponse.fromJson(value);
        case 'ReviewAnswer':
          return ReviewAnswer.fromJson(value);
        case 'ReviewItem':
          return ReviewItem.fromJson(value);
        case 'ReviewPage':
          return ReviewPage.fromJson(value);
        case 'ReviewParts':
          return ReviewParts.fromJson(value);
        case 'ReviewSummary':
          return ReviewSummary.fromJson(value);
        case 'ScheduleBody':
          return ScheduleBody.fromJson(value);
        case 'SessionListItemResponse':
          return SessionListItemResponse.fromJson(value);
        case 'SessionResponse':
          return SessionResponse.fromJson(value);
        case 'SubidaImagenResponse':
          return SubidaImagenResponse.fromJson(value);
        case 'SugerenciaOficioBody':
          return SugerenciaOficioBody.fromJson(value);
        case 'SugerenciaOficioResponse':
          return SugerenciaOficioResponse.fromJson(value);
        case 'Suggestion':
          return Suggestion.fromJson(value);
        case 'SuspensionAppealBody':
          return SuspensionAppealBody.fromJson(value);
        case 'SuspensionAppealView':
          return SuspensionAppealView.fromJson(value);
        case 'TechnicianAbsentResponse':
          return TechnicianAbsentResponse.fromJson(value);
        case 'TechnicianDeletedEventBody':
          return TechnicianDeletedEventBody.fromJson(value);
        case 'TechnicianHiddenEventBody':
          return TechnicianHiddenEventBody.fromJson(value);
        case 'TechnicianListResponse':
          return TechnicianListResponse.fromJson(value);
        case 'TechnicianProfileBody':
          return TechnicianProfileBody.fromJson(value);
        case 'TechnicianProfileDetail':
          return TechnicianProfileDetail.fromJson(value);
        case 'TechnicianProfileResponse':
          return TechnicianProfileResponse.fromJson(value);
        case 'TechnicianRegisteredEventBody':
          return TechnicianRegisteredEventBody.fromJson(value);
        case 'TechnicianResponse':
          return TechnicianResponse.fromJson(value);
        case 'TechnicianService':
          return TechnicianService.fromJson(value);
        case 'TechnicianServiceList':
          return TechnicianServiceList.fromJson(value);
        case 'TecnicoPublicoConversacion':
          return TecnicoPublicoConversacion.fromJson(value);
        case 'TextoDeConversacionInterno':
          return TextoDeConversacionInterno.fromJson(value);
        case 'TimeRangeDto':
          return TimeRangeDto.fromJson(value);
        case 'TrabajoClient':
          return TrabajoClient.fromJson(value);
        case 'TrabajoFinishedItem':
          return TrabajoFinishedItem.fromJson(value);
        case 'TrabajoFinishedPage':
          return TrabajoFinishedPage.fromJson(value);
        case 'TrabajoPlace':
          return TrabajoPlace.fromJson(value);
        case 'TrabajoQuoteResponse':
          return TrabajoQuoteResponse.fromJson(value);
        case 'TrabajoResponse':
          return TrabajoResponse.fromJson(value);
        case 'TrabajoSummary':
          return TrabajoSummary.fromJson(value);
        case 'TrabajoVerificationResponse':
          return TrabajoVerificationResponse.fromJson(value);
        case 'TrabajoVisitResponse':
          return TrabajoVisitResponse.fromJson(value);
        case 'TradeChangedEventBody':
          return TradeChangedEventBody.fromJson(value);
        case 'TradeDetailResponse':
          return TradeDetailResponse.fromJson(value);
        case 'TradeRequestBody':
          return TradeRequestBody.fromJson(value);
        case 'TradeRequestGroup':
          return TradeRequestGroup.fromJson(value);
        case 'TradeRequestPage':
          return TradeRequestPage.fromJson(value);
        case 'TradeRequestResponse':
          return TradeRequestResponse.fromJson(value);
        case 'TrustNotice':
          return TrustNotice.fromJson(value);
        case 'TrustedTechnician':
          return TrustedTechnician.fromJson(value);
        case 'TrustedTechnicianPage':
          return TrustedTechnicianPage.fromJson(value);
        case 'TurnoBody':
          return TurnoBody.fromJson(value);
        case 'TurnoResponse':
          return TurnoResponse.fromJson(value);
        case 'UltimoMensajeView':
          return UltimoMensajeView.fromJson(value);
        case 'UnreadCountResponse':
          return UnreadCountResponse.fromJson(value);
        case 'UpdateAddressRequest':
          return UpdateAddressRequest.fromJson(value);
        case 'UpdateConsentRequest':
          return UpdateConsentRequest.fromJson(value);
        case 'UpdateItemRequest':
          return UpdateItemRequest.fromJson(value);
        case 'UpdateNoticePreferencesRequest':
          return UpdateNoticePreferencesRequest.fromJson(value);
        case 'UpdateProfileRequest':
          return UpdateProfileRequest.fromJson(value);
        case 'UpdateServiceBody':
          return UpdateServiceBody.fromJson(value);
        case 'UpdateTechnicianBody':
          return UpdateTechnicianBody.fromJson(value);
        case 'UpdateTradeBody':
          return UpdateTradeBody.fromJson(value);
        case 'ValidationProblemDetails':
          return ValidationProblemDetails.fromJson(value);
        case 'VerificacionDeEliminacion':
          return VerificacionDeEliminacion.fromJson(value);
        case 'VerificationCreatedResponse':
          return VerificationCreatedResponse.fromJson(value);
        case 'VerificationDecisionBody':
          return VerificationDecisionBody.fromJson(value);
        case 'VerificationDecisionResult':
          return VerificationDecisionResult.fromJson(value);
        case 'VerificationDetail':
          return VerificationDetail.fromJson(value);
        case 'VerificationPhotoLink':
          return VerificationPhotoLink.fromJson(value);
        case 'VerificationPhotoResponse':
          return VerificationPhotoResponse.fromJson(value);
        case 'VerificationPhotoStateResponse':
          return VerificationPhotoStateResponse.fromJson(value);
        case 'VerificationQueueItem':
          return VerificationQueueItem.fromJson(value);
        case 'VerificationQueuePage':
          return VerificationQueuePage.fromJson(value);
        case 'VerificationSentResponse':
          return VerificationSentResponse.fromJson(value);
        case 'VerificationStatusResponse':
          return VerificationStatusResponse.fromJson(value);
        case 'VisitCustomer':
          return VisitCustomer.fromJson(value);
        case 'VisitPlace':
          return VisitPlace.fromJson(value);
        case 'VisitRescheduleProposal':
          return VisitRescheduleProposal.fromJson(value);
        case 'VisitResponse':
          return VisitResponse.fromJson(value);
        case 'VisitTechnician':
          return VisitTechnician.fromJson(value);
        case 'WaitlistRequest':
          return WaitlistRequest.fromJson(value);
        case 'WaitlistResponse':
          return WaitlistResponse.fromJson(value);
        case 'WaitlistZone':
          return WaitlistZone.fromJson(value);
        case 'WaitlistZonePage':
          return WaitlistZonePage.fromJson(value);
        case 'WorkPhotoListResponse':
          return WorkPhotoListResponse.fromJson(value);
        case 'WorkPhotoResponse':
          return WorkPhotoResponse.fromJson(value);
        case 'ZonaColoniaResponse':
          return ZonaColoniaResponse.fromJson(value);
        case 'ZonaResponse':
          return ZonaResponse.fromJson(value);
        default:
          dynamic match;
          if (value is List && (match = _regList.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toList(growable: growable);
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toSet();
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)?.group(1)) != null) {
            return Map<String, dynamic>.fromIterables(
              value.keys.cast<String>(),
              value.values.map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,)),
            );
          }
      }
    } on Exception catch (error, trace) {
      throw ApiException.withInner(HttpStatus.internalServerError, 'Exception during deserialization.', error, trace,);
    }
    throw ApiException(HttpStatus.internalServerError, 'Could not find a suitable class for deserialization',);
  }
}

/// Primarily intended for use in an isolate.
class DeserializationMessage {
  const DeserializationMessage({
    required this.json,
    required this.targetType,
    this.growable = false,
  });

  /// The JSON value to deserialize.
  final String json;

  /// Target type to deserialize to.
  final String targetType;

  /// Whether to make deserialized lists or maps growable.
  final bool growable;
}

/// Primarily intended for use in an isolate.
Future<dynamic> decodeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : json.decode(message.json);
}

/// Primarily intended for use in an isolate.
Future<dynamic> deserializeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : ApiClient.fromJson(
        json.decode(message.json),
        targetType,
        growable: message.growable,
      );
}

/// Primarily intended for use in an isolate.
Future<String> serializeAsync(Object? value) async => value == null ? '' : json.encode(value);
