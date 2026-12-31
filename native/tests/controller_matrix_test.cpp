#ifdef NDEBUG
#undef NDEBUG
#endif
#include "controller_matrix.h"
#include <cassert>
using namespace xbox_core;
int main() {
  auto buttons=ButtonMappingMatrix::Identity();
  assert(buttons.Apply(0xA55AU)==0xA55AU);
  buttons.rows[0]=1U<<1; buttons.rows[1]=0; buttons.rows[2]=(1U<<2)|(1U<<3);
  assert(buttons.Apply(0x0005U)==0x000AU);
  auto axes=AxisTransformMatrix::Identity();
  auto same=axes.Apply({-32768,-1234,2345,32767});
  assert(same[0]==-32768 && same[1]==-1234 && same[2]==2345 && same[3]==32767);
  axes.values[0][0]=-AxisTransformMatrix::kOne;
  auto inverted=axes.Apply({12000,-9000,100,-100});
  assert(inverted[0]==-12000 && inverted[1]==-9000);
  axes=AxisTransformMatrix::Identity();
  axes.values[0][0]=0; axes.values[0][2]=AxisTransformMatrix::kOne;
  axes.values[1][1]=0; axes.values[1][3]=AxisTransformMatrix::kOne;
  axes.values[2][2]=0; axes.values[2][0]=AxisTransformMatrix::kOne;
  axes.values[3][3]=0; axes.values[3][1]=AxisTransformMatrix::kOne;
  auto swapped=axes.Apply({1,2,3,4});
  assert(swapped[0]==3 && swapped[1]==4 && swapped[2]==1 && swapped[3]==2);
  ControllerMatrixProfile profile{};
  profile.left_deadzone=5000;
  ControllerState state{}; state.buttons=1; state.left_trigger=80; state.right_trigger=190;
  state.left_x=1000; state.left_y=-1000; state.right_x=12000; state.right_y=-4000;
  auto mapped=ApplyControllerMatrix(state,profile);
  assert(mapped.buttons==1 && mapped.left_trigger==80 && mapped.right_trigger==190);
  assert(mapped.left_x==0 && mapped.left_y==0);
  assert(mapped.right_x==12000 && mapped.right_y==-4000);
  profile.left_deadzone=0; profile.axes.values[0][0]=2*AxisTransformMatrix::kOne;
  mapped=ApplyControllerMatrix(state,profile);
  assert(mapped.left_x==2000);
  return 0;
}
