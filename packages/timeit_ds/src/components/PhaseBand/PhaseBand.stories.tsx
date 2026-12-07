import type { Meta, StoryObj } from '@storybook/react-vite';
import { PhaseBand } from './PhaseBand';

const meta = {
  title: 'Components/PhaseBand',
  component: PhaseBand,
  tags: ['autodocs'],
} satisfies Meta<typeof PhaseBand>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
