class StatusModel {
  String ?accepted;
  String ?rejected;
  String ?onTrack;
  String ?offTrack;

  StatusModel({this.accepted, this.rejected, this.onTrack, this.offTrack});

  StatusModel.fromJson(Map<String, dynamic> json) {
    accepted = json['accepted']?? json['Accepted'];
    rejected = json['rejected']?? json['Rejected']; ;
    onTrack = json['onTrack']?? json['OnTrack'];
    offTrack = json['offTrack']??   json['OffTrack'];
  }


}
